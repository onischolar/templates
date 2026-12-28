#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k, d: "") = meta.at(k, default: d)
  let c = (lab, value) => [#lab：#value]
  let checkbox(marked) = box(width: .85em, height: .85em, stroke: .4pt, if marked { align(center + horizon, [✓]) })
  let n(..nums) = {
    let p = nums.pos()
    let x = p.last()
    if p.len() == 1 { [#numbering("一", x)、] }
    else if p.len() == 2 { [（#numbering("一", x)）] }
    else if p.len() == 3 { [#x.] }
    else { [(#x)] }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 25mm, y: 20mm))
  set text(font: zh-serif + latin-serif, size: 12pt, lang: "zh", region: "CN", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 6pt, first-line-indent: (amount: 2em, all: true))
  set heading(numbering: n)
  show heading: set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt)
  show table: set text(size: 10.5pt)
  show table: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show figure.caption: set par(first-line-indent: 0pt)
  show footnote.entry: set text(size: 10.5pt)
  {
    set par(first-line-indent: 0pt)
    align(center, {
      v(1fr)
      block(text(size: 24pt, weight: "bold", [东北师范大学]))
      v(7mm)
      block(text(size: 22pt, weight: "bold", [研究生学位论文开题报告]))
      v(1.1fr)
    })
    align(center, block(width: 135mm, align(left, {
      block(c([论文题目], meta.title))
      if named { block(c([报告人姓名], names.join("、"))) }
      block(c([研究方向], g("field")))
      block(c([学科专业], g("major")))
      block(c([年级], g("grade")))
      let l = g("level", d: "master") == "doctor"
      let k = g("kind", d: "academic") == "academic"
      block[学历层次：博士生#checkbox(l)　硕士生#checkbox(not l)]
      block[学位类型：学术学位#checkbox(k)　专业学位#checkbox(not k)]
      if named { block(c([指导教师], g("supervisor"))) }
      block(c([培养单位], g("school")))
    })))
    v(1fr)
  }
  pagebreak(weak: true)
  set page(numbering: "1", number-align: center + bottom)
  counter(page).update(1)
  slots.body
  if slots.bibliography not in (none,[],[ ]) {
    heading[参考文献]
    {(slots.at("bib_manual", default: none));
      if slots.bib_entries.len()>0{
        let numbered=meta.at("style",default:none) not in (none,"","gb-t-7714-2025-note") and slots.bib_entries.any(e=>e.label!=none)
        let entries=if numbered {slots.bib_entries}else{slots.bib_entries.sorted(key: e => e.at("order", default: e.index)).enumerate().map(((i,e)) => (..e, label: text("[" + str(i + 1) + "]")))}
        oni-bib-default(mode: "hanging",entries:entries)
      }}
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots {render-appendix(slots.appendix, bare:{heading(numbering: none)[附录]})}
  if named {
    block(above: 15pt, [指导教师签字：　　　　　　　　　年　　月　　日])
    if g("review_pdf") != "" { pagebreak(weak: true); oni-embed-pdf-pages(g("review_pdf")) }
    else {
      pagebreak(weak: true)
      set par(first-line-indent: 0pt)
      align(center, text(size: 16pt, weight: "bold", [审查小组意见]))
      v(10pt)
      align(center)[开题报告审查小组成员名单]
      table(columns: (1fr, 1fr, 2fr), stroke: .5pt, inset: 6pt, align: center,
        [姓　名], [职　称], [工 作 单 位],
        [], [], [], [], [], [], [], [], [])
      v(16pt)
      block(stroke: .5pt, inset: 8pt, width: 100%, {
        [审查结论]
        v(7pt)
        [合　格，修改后可以进入学位论文撰写阶段　#checkbox(false)]
        parbreak()
        [不合格，需再次进行学位论文开题报告　　　#checkbox(false)]
        if "review-notes" in slots { parbreak(); slots.at("review-notes") }
        v(12pt)
        align(right)[组长签字：　　　　　　　\ 单位公章：　　　　　　年　　月　　日]
      })
    }
  }
}
