const worker = {
  fetch(request: Request): Response {
    const { pathname } = new URL(request.url);
    if (pathname === "/") {
      return new Response("__NAME__\n");
    }

    return new Response("Not found\n", { status: 404 });
  },
};

export default worker;
