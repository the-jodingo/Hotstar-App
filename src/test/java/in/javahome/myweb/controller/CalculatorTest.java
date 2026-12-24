package in.javahome.myweb.controller;

import static org.junit.Assert.assertEquals;

import org.junit.Test;

public class CalculatorTest {
	private final Calculator cal = new Calculator();

	@Test
	public void adds() {
		assertEquals(30, cal.add(10, 20));
	}

	@Test
	public void multiplies() {
		assertEquals(200, cal.multiply(10, 20));
	}

	@Test
	public void subtracts() {
		assertEquals(-10, cal.sub(10, 20));
	}
}
