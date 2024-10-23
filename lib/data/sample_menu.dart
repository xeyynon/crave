import '../models/menu.dart';

/// Vendors, items and prices copied from the Crave website (`script.js`).
/// The prices are samples (owner, 2026-12-07); the order screens label them.
const sampleMenu = Menu(
  isSample: true,
  // The website's "Estimated Delivery Fee: $2.00".
  deliveryFee: Cents(200),
  locations: [
    FoodLocation(
      id: 'rock-plaza',
      name: 'Rock Plaza',
      vendors: [
        Vendor(
          id: 'swagat',
          name: 'Swagat',
          items: [
            MenuItem(
              id: 'swagat-paneer-butter-masala',
              name: 'Paneer Butter Masala',
              price: Cents(800),
            ),
            MenuItem(
              id: 'swagat-dal-makhani',
              name: 'Dal Makhani',
              price: Cents(750),
            ),
            MenuItem(
              id: 'swagat-vegetable-biryani',
              name: 'Vegetable Biryani',
              price: Cents(650),
            ),
            MenuItem(
              id: 'swagat-butter-naan',
              name: 'Butter Naan',
              price: Cents(200),
            ),
          ],
        ),
        Vendor(
          id: 'olive',
          name: 'Olive',
          items: [
            MenuItem(
              id: 'olive-pasta-arrabiata',
              name: 'Pasta Arrabiata',
              price: Cents(850),
            ),
            MenuItem(
              id: 'olive-margherita-pizza',
              name: 'Margherita Pizza',
              price: Cents(900),
            ),
            MenuItem(
              id: 'olive-garlic-bread',
              name: 'Garlic Bread',
              price: Cents(300),
            ),
          ],
        ),
      ],
    ),
    FoodLocation(
      id: 'food-street',
      name: 'Food Street',
      vendors: [
        Vendor(
          id: 'bits-and-bytes',
          name: 'Bits and Bytes',
          items: [
            MenuItem(
              id: 'bits-chicken-biryani',
              name: 'Chicken Biryani',
              price: Cents(950),
            ),
            MenuItem(
              id: 'bits-paneer-tikka',
              name: 'Paneer Tikka',
              price: Cents(800),
            ),
            MenuItem(
              id: 'bits-veg-pakora',
              name: 'Veg Pakora',
              price: Cents(450),
            ),
            MenuItem(
              id: 'bits-chole-bhature',
              name: 'Chole Bhature',
              price: Cents(700),
            ),
          ],
        ),
        Vendor(
          id: 'zu-zu',
          name: 'Zu Zu',
          items: [
            MenuItem(
              id: 'zuzu-veg-thali',
              name: 'Veg Thali',
              price: Cents(1000),
            ),
            MenuItem(
              id: 'zuzu-fish-curry',
              name: 'Fish Curry',
              price: Cents(1200),
            ),
            MenuItem(id: 'zuzu-samosa', name: 'Samosa', price: Cents(200)),
            MenuItem(id: 'zuzu-lassi', name: 'Lassi', price: Cents(350)),
          ],
        ),
        Vendor(
          id: 'oasis',
          name: 'Oasis Restaurant',
          items: [
            MenuItem(
              id: 'oasis-methi-thepla',
              name: 'Methi Thepla',
              price: Cents(500),
            ),
            MenuItem(
              id: 'oasis-dal-tadka',
              name: 'Dal Tadka',
              price: Cents(600),
            ),
            MenuItem(
              id: 'oasis-kadai-chicken',
              name: 'Kadai Chicken',
              price: Cents(1000),
            ),
            MenuItem(id: 'oasis-pulao', name: 'Pulao', price: Cents(700)),
          ],
        ),
        Vendor(
          id: 'cake-stories',
          name: 'Cake Stories',
          items: [
            MenuItem(
              id: 'cake-chocolate-slice',
              name: 'Chocolate Cake Slice',
              price: Cents(350),
            ),
            MenuItem(
              id: 'cake-red-velvet-slice',
              name: 'Red Velvet Cake Slice',
              price: Cents(400),
            ),
            MenuItem(id: 'cake-cupcake', name: 'Cupcake', price: Cents(250)),
          ],
        ),
        Vendor(
          id: 'ice-cream-bakery',
          name: 'Ice Cream Bakery',
          items: [
            MenuItem(
              id: 'icb-vanilla',
              name: 'Vanilla Ice Cream',
              price: Cents(150),
            ),
            MenuItem(
              id: 'icb-chocolate',
              name: 'Chocolate Ice Cream',
              price: Cents(150),
            ),
            MenuItem(id: 'icb-falooda', name: 'Falooda', price: Cents(300)),
          ],
        ),
      ],
    ),
    FoodLocation(
      id: 'maggie-hotspot',
      name: 'Maggie Hotspot',
      vendors: [
        Vendor(
          id: 'maggie-hotspot',
          name: 'Maggie Hotspot',
          items: [
            MenuItem(
              id: 'maggie-classic',
              name: 'Classic Maggi',
              price: Cents(200),
            ),
            MenuItem(
              id: 'maggie-masala',
              name: 'Masala Maggi',
              price: Cents(250),
            ),
            MenuItem(
              id: 'maggie-cheese',
              name: 'Cheese Maggi',
              price: Cents(300),
            ),
          ],
        ),
      ],
    ),
  ],
);
