// ignore_for_file: deprecated_member_use

import 'package:beauty_app/core/errors/failures.dart';
import 'package:beauty_app/features/dashboard/domain/entities/product.dart';
import 'package:beauty_app/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:beauty_app/shared/widgets/empty_state_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

const _lowStockAt = 5;

class DashboardInventoryScreen extends ConsumerStatefulWidget {
  const DashboardInventoryScreen({super.key});

  @override
  ConsumerState<DashboardInventoryScreen> createState() => _DashboardInventoryScreenState();
}

class _DashboardInventoryScreenState extends ConsumerState<DashboardInventoryScreen> {

final _busy = <String>{};

Future<void> _save(Product p,int qty) async{
  if(_busy.contains(p.id)) return;
  setState(() => _busy.add(p.id));
  final failure = await ref.read(dashboardManagementNotifierProvider.notifier).setProductStock(p.id, qty < 0 ? 0 : qty);
  if(!mounted) return;
  setState(() => _busy.remove(p.id));
  if(failure != null){
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message)));
  }
}

Future<void> _setExact(Product p) async{
  var text = '${p.stockQuantity}';
  final qty = await showDialog<int>(context: context, builder: (ctx) =>AlertDialog(
    title: Text(p.name,maxLines: 1,overflow: TextOverflow.ellipsis,),
    content: TextFormField(
      initialValue: text,
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(labelText: 'Units in stock'),
      onChanged: (v) => text = v,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(ctx) , 
        child: Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, int.tryParse(text) ?? p.stockQuantity), 
          child: const Text('Save'))
    ],
  ));
  if(qty != null && qty != p.stockQuantity) _save(p, qty);
}

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(businessProductsProvider);

    return  Scaffold(
      appBar: AppBar(title: Text('Inventory'),),
      body: products.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator(),),
        data: (list){
          if(list.isEmpty){
            return const Center(
              child: Padding(padding: EdgeInsets.all(24),child: EmptyStateCard(icon: Ionicons.cart_outline, title: 'No products yet', message: 'Add a product and its stock will appear here.'),),
            );
          }
          final sorted = [...list]..sort((a,b) => a.stockQuantity.compareTo(b.stockQuantity));
          final out = list.where((p) => p.stockQuantity == 0).length;
          list.where((p) => p.stockQuantity > 0 && p.stockQuantity <= _lowStockAt).length;

          return RefreshIndicator(
            onRefresh: () => ref.read(businessProductsProvider.notifier).refresh(),
             child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    _stat('Products', list.length, Colors.blueGrey),
                    _stat('Low Stock', list.length, Colors.orange.shade800),
                    _stat('Out of stock', out , Theme.of(context).colorScheme.error )
                  ],
                ),
                const SizedBox(height: 16,),
                for(final p in sorted)
                _StockTile(
                  product:p,
                  busy: _busy.contains(p.id),
                  onAdjust: (d) =>_save(p, p.stockQuantity + d),
                  onEdit: () => _setExact(p)
                )
              ],
             )
             );
        },
         error: (error,_) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(error is Failure ? error.message : error.toString(),
                textAlign: TextAlign.center),
                TextButton(
                  onPressed: () => ref.read(businessProductsProvider.notifier).refresh(), 
                  child: const Text('Try Again'))
              ],
            ),
            ),
         ),
        ),
    );
  }

  Widget _stat(String label, int n, Color color) => Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Text(
                '$n',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color
                ),
                
              ),
              Text(label, style: const TextStyle(fontSize: 12),)
            ],
          ),
          ),
      ),
  );


  
}

 class _StockTile extends  StatelessWidget{
    const _StockTile({
      required this.product,
      required this.busy,
      required this.onAdjust,
      required this.onEdit
    });

    final Product product;
    final bool busy;
    final ValueChanged<int> onAdjust;
    final VoidCallback onEdit;

    @override
  Widget build(BuildContext context) {
    final p = product;
    final scheme = Theme.of(context).colorScheme;
    final out  =  p.stockQuantity == 0;
    final low = !out && p.stockQuantity <= _lowStockAt;
    final color =  out ? scheme.error : low ? Colors.orange.shade800 : scheme.primary;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 52,
                height: 52,
                child: p.images.isEmpty ? ColoredBox(color: scheme.surfaceContainerHighest, child: const Icon(Ionicons.cart_outline),) : Image.network(p.images.first,fit: BoxFit.cover, errorBuilder: (_,_,_) => const Icon(Ionicons.image_outline),),
                
              ),
            ),
            const SizedBox(width: 12,),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Text(p.name, 
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),),
                    Text(
                      out ?  'Out of stock' : low ? 'Low stock' : 'In stock',style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600
                      ),
                    ),
                    if((p.sku ?? '').isNotEmpty)
                    Text('SKU ${p.sku}', style: const TextStyle(fontSize: 11),)
                ],
              )
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: busy || out ? null : () =>onAdjust(-1),
                 icon: const Icon(Ionicons.remove_circle_outline)
                 ),
                 InkWell(
                  onTap: busy ? null : onEdit,
                  child: SizedBox(
                    width: 36,
                    child: Center(
                      child: busy ? 
                      const SizedBox(
                        width: 16,
                        height: 16, 
                        child: CircularProgressIndicator(strokeWidth: 2)
                        ,) : Text('${p.stockQuantity}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16
                        ),)
                    ),
                  ),
                 ),
                 IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: busy ? null : () => onAdjust(1),
                   icon: const Icon(Ionicons.add_circle_outline)
                   )
          ],
        ),
        ),
    );
  }
    
  }