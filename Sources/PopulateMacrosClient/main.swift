import PopulateMacros

@Prefilled
struct BasicUser {
	let id: Int
	let name: String
	let nickname: String?
	let active: Bool?
}

@Prefilled(fillOptionals: true)
struct FilledUser {
	let id: Int?
	let name: String?
	let isAdmin: Bool?
}

let basic = BasicUser.mock()
let basicFilled = FilledUser.prefilled()
print("BasicUser.mock():", basic)
print("FilledUser.prefilled():", basicFilled)

@Prefilled
struct LineItem {
	let id: String
	let quantity: Int
	let price: Double?
}

@Prefilled(fillOptionals: true)
struct CustomerProfile {
	let id: String?
	let name: String?
	let email: String?
}

@Prefilled
struct Order {
	let id: String
	let customer: CustomerProfile?
	let items: [LineItem]?
	let note: String?
	let isPaid: Bool?
}

@Prefilled(fillOptionals: true)
struct OrderFilled {
	let id: String?
	let customer: CustomerProfile?
	let items: [LineItem]?
	let note: String?
	let isPaid: Bool?
}

let orderNil = Order.mock()
let orderFilled = OrderFilled.prefilled()
print("Order.mock():", orderNil)
print("OrderFilled.prefilled():", orderFilled)

let deepOrder = OrderFilled(
	id: "order-123",
	customer: CustomerProfile.mock(),
	items: [LineItem.mock(), LineItem.prefilled()],
	note: "sample note",
	isPaid: false
)

print("Custom deepOrder:", deepOrder)
