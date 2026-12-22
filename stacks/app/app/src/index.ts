interface Env {
  COMMIT_SHA: string;
}

const worker = {
  fetch(request: Request, env: Env): Response {
    const { pathname } = new URL(request.url);
    if (pathname === "/") {
      return new Response("__NAME__\n");
    }
    // The job `verify` reads it, to prove that a stage runs the commit it should.
    if (pathname === "/version") {
      return Response.json({ commit: env.COMMIT_SHA });
    }

    return new Response("Not found\n", { status: 404 });
  },
};

export default worker;
