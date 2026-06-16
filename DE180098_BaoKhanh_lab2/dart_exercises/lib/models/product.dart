class Product {

  int id;
  String name;
  double price;
  int quantity;

  Product(
    this.id,
    this.name,
    this.price,
    this.quantity,
  );

  double total() {
    return price * quantity;
  }
}