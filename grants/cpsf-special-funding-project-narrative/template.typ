#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let get(k) = meta.at(k, default: "")
  let use(k) = { let value = slots.at(k, default: []); if value == none { [] } else { value } }
  let border = .5pt
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (x: 60pt, top: 72pt, bottom: 62pt), header: none, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3.6pt, spacing: 3.6pt, justify: true, first-line-indent: (amount: 2em, all: true))
  show figure.where(kind: image): set block(above: 15.6pt, below: 15.6pt)
  set heading(numbering: (..n) => {
    let v = n.pos()
    if v.len() == 1 { numbering("1.", ..v) }
    else if v.len() <= 3 { numbering("1.1", ..v) }
    else { "[" + numbering("1.1", ..v) + "]" }
  })
  let opt(field, key, label) = label + if get(field) == key { [☑] } else { [□] }
  let cell(c, across: 1) = table.cell(colspan: across, c)
  let empty(k) = if get(k) != "" { text(get(k)) } else { [] }
  let fields = {
    set par(first-line-indent: 0pt, justify: false)
    align(center, text(font: zh-sans, size: 15pt)[二、申报项目])
    v(18pt)
    table(columns: (63pt, 180pt, 113.3pt, 1fr), stroke: border, inset: (x: 5.5pt, y: 8pt),
      [名　称], cell(meta.title, across: 3),
      [研究类别], cell({opt("research_type","basic", [基础研究]); h(28pt);opt("research_type","applied", [应用基础]);h(28pt);opt("research_type","technology", [技术开发])}, across:3),
      [项目来源], cell({
        opt("source","cpsf", [中国博士后科学基金面上资助项目]); h(17pt); opt("source","nsfc", [国家自然科学基金项目]); parbreak()
        opt("source","nssfc", [国家社科基金项目]); h(11pt); opt("source","other", [其他国家级项目]); h(11pt); opt("source","self", [自选项目])
      }, across: 3),
      cell(grid(columns: (101pt, 1fr), [项目所属一级学科], empty("discipline_a")), across: 2),
      [项目所属二级学科], empty("discipline_b"),
      cell(grid(columns: (101pt, 1fr), [交叉一级学科], empty("cross_a")), across: 2), [交叉二级学科], empty("cross_b"),
      [关键词], cell(block(height:59.5pt, meta.at("keywords_list", default: ()).join("；") + if meta.at("keywords_list", default: ()).len() == 0 { [（限5个）] } else { [] }), across: 3),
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
    let ht = measure(block(width: 464.3pt, above: 0pt, below: 0pt, inside)).height
    block(width: 100%, above: 0pt, below: 0pt, inset: (x: 5.5pt, y: 9.5pt), stroke: border, breakable: true, {
      inside
      if ht < h - 19pt { v(h - 19pt - ht) }
    })
  }
  region([1. 项目简介], [（限500字）], slots.body, 257.4pt)
  br()
  region([2. 研究内容], [（限2000字。研究项目主要内容、主要创新点、项目的预期目标、科学意义、应用前景等。）], use("content"), 671pt)
  br()
  region([3.研究方法], [（限2000字。研究计划、拟采取的研究方法、实验方案、技术路线、已具备的条件及目前进展的情况。）], use("method"), 393.6pt)
  align(center, block(sticky:true,above:9pt,below:7pt,text(font:zh-sans,size:15pt)[三、承诺]))
  block(width:100%, above:0pt,below:0pt,inset:(x:7pt,y:17pt), stroke:border, breakable:false,[
    本人承诺：所有申报材料和相关内容真实准确，不涉及国家秘密，本人不存在违背科研诚信要求的行为；在中国博士后科学基金项目申请、评审和执行全过程中，恪守职业规范和科学道德，遵守评审规则和工作纪律；尊重科研规律，弘扬科学家精神，遵守科研伦理道德和作风学风要求，认真开展科研工作；严格依规使用资助经费，中国博士后科学基金科研资助经费全部依规用于与研究工作相关的支出。如违背上述承诺，本人将承担相关责任，接受相关处理。
    #v(90pt)
  ])
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) { br(); text(font: zh-sans)[参考文献]; render-bib(slots.bibliography) }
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
