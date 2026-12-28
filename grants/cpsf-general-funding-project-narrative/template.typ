#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let get(k) = meta.at(k, default: "")
  let use(k) = { let value = slots.at(k, default: []); if value == none { [] } else { value } }
  let border = .5pt
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (x: 62.1pt, top: 85.3pt, bottom: 62pt), header: none, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3.6pt, spacing: 3.6pt, justify: true, first-line-indent: (amount: 2em, all: true))
  show figure.where(kind: image): set block(above: 15.6pt, below: 15.6pt)
  set heading(numbering: (..n) => {
    let v = n.pos()
    if v.len() == 1 { numbering("1.", ..v) }
    else if v.len() <= 3 { numbering("1.1", ..v) }
    else { "[" + numbering("1.1", ..v) + "]" }
  })
  let opt(key, label) = label + if get("source") == key { [☑] } else { [□] }
  let cell(c, across: 1) = table.cell(colspan: across, c)
  let empty(k) = if get(k) != "" { text(get(k)) } else { [] }
  let fields = {
    set par(first-line-indent: 0pt, justify: false)
    align(center, text(font: zh-sans, size: 15.9pt)[二、项目信息])
    v(18pt)
    table(columns: (62.8pt, 163.4pt, 101pt, 1fr), stroke: border, inset: (x: 5.5pt, y: 8pt),
      [项目名称], cell(meta.title, across: 3),
      [项目来源], cell({
        opt("self", [自选]); h(11pt); opt("mentor", [合作导师项目]); h(11pt)
        opt("fund", [自主获得的国家或省部级课题]); h(11pt); opt("other", [其他])
      }, across: 3),
      cell(grid(columns: (101pt, 1fr), [项目所属一级学科], empty("discipline_a")), across: 2),
      [项目所属二级学科], empty("discipline_b"),
      cell(grid(columns: (101pt, 1fr), [交叉一级学科], empty("cross_a")), across: 2), [交叉二级学科], empty("cross_b"),
      [关键词], cell(meta.at("keywords_list", default: ()).join("；") + if meta.at("keywords_list", default: ()).len() == 0 { [（限5个）] } else { [] }, across: 3),
    )
  }
  fields
  let br() = pagebreak(weak: true)
  let region(label, hint, content, h) = context {
    let inside = {
      set par(first-line-indent: 0pt)
      block(sticky: true, above: 0pt, below: 4pt, text(font: zh-sans, label) + hint)
      {
        set par(first-line-indent: (amount: 24pt, all: true))
        show heading: set par(first-line-indent: 0pt)
        show table.cell: set par(first-line-indent: 0pt)
        show figure.caption: set par(first-line-indent: 0pt)
        content
      }
    }
    let ht = measure(block(width: 460.1pt, above: 0pt, below: 0pt, inside)).height
    block(width: 100%, above: 0pt, below: 0pt, inset: (x: 5.5pt, y: 9.5pt), stroke: border, breakable: true, {
      inside
      if ht < h - 19pt { v(h - 19pt - ht) }
    })
  }
  br()
  region([1. 选题依据], [（国内外研究现状及选题价值，限1000字）], slots.body, 242.1pt)
  region([2. 研究内容], [（研究对象，拟解决的关键科学问题，研究目标，限2000字）], use("content"), 317.3pt)
  br()
  region([3.研究方案], [（限2000字）], use("method"), 351.9pt)
  region([4.特色与创新之处], [（限1000字）], use("innovation"), 331.9pt)
  br()
  region([5.研究计划及预期成果], [（限500字）], use("schedule"), 333.6pt)
  region([6.研究基础], [（与本项目相关的研究工作积累和已取得的研究工作成绩；已具备的科研条件，尚缺少的科研条件和拟解决的途径；正在承担的与本项目相关的科研项目情况，限1000字）], use("foundation"), 331.1pt)
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    br()
    text(font: zh-sans)[参考文献]
    render-bib(slots.bibliography)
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
  if use("appendix") not in (none,[],[ ]) {render-appendix(use("appendix"), bare:{br(); text(font: zh-sans)[附录]})}
}
