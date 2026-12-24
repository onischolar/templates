#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let named = not meta.is_blind
  let who = if named { meta.authors.map(a => a.name) } else { () }
  let field(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let cn = latin-serif.slice(0,2) + zh-serif + latin-serif
  let sans = zh-sans + latin-sans
  let school = [中国农业大学]
  let nth(..seq) = {
    let p = seq.pos()
    let k=p.last()
    if p.len()==1 { [#numbering("一",k)、] }
    else if p.len()==2 { [（#numbering("一",k)）] }
    else if p.len()==3 { [#k.] }
    else { [（#k）] }
  }
  let r(label,value) = (label,[#value])
  let gridform(data) = grid(columns: (auto,1fr), row-gutter: 13pt, column-gutter: 6pt,
    align: (right, left), ..data.map(pair => (pair.first(), block(width: 100%,
      stroke: (bottom: .4pt), inset:(bottom:2pt), pair.last()))).flatten())
  set document(title: meta.title, author: who)
  set page(paper: "a4", margin: 25mm)
  set text(font:cn, size:12pt, top-edge:1em, bottom-edge:0pt, lang:"zh", region:"CN")
  set par(leading:8pt, spacing:8pt, first-line-indent:(amount:2em,all:true), justify:true)
  set heading(numbering:nth)
  show heading: set text(font: cn, size: 12pt, weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show heading.where(level:1): set text(font: cn, size:16pt)
  show heading.where(level:2): set text(size: 14pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:cn,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table: set par(first-line-indent:0pt)
  show table: set text(font:cn,size:10.5pt)
  if named and field("cover_pdf") != "" { oni-embed-pdf-pages(field("cover_pdf")) }
  else {
    align(center, {
      set par(first-line-indent: 0pt, justify: false)
      v(27mm)
      grid(columns:(1fr,auto),align:(left+top,right+top),
        image("school-shield.png",width:32mm),
        table(columns:(29mm,),rows:(9mm,16mm),stroke:.4pt,align:center,inset:1pt,[成绩],[]))
      v(17mm)
      block(text(font:cn,size:42pt,school))
      v(4mm)
      block(text(font:cn,size:42pt)[实习报告])
      v(3mm)
      if field("semester") != "" { block(text(size:26pt)[（#field("semester")）]) }
      else { v(26pt) }
      v(8mm)
      let labels = {
        (r([报告题目：],meta.title), r([课程名称：],field("course")),r([任课教师：],if named{field("supervisor")}else{""}),
         r([班　　级：],field("group")),r([学　　号：],if named{field("student_no")}else{""}),r([姓　　名：],who.join("、")))
      }
      block(width: 117mm,text(size:18pt,gridform(labels)))
      v(.5fr)
    })
  }
  pagebreak(weak:true)
  align(center,text(size:22pt,font:sans,weight:"bold",meta.title))
  slots.body
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    heading(numbering:none,outlined:false)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if s("appendix") != none { heading(numbering:none,outlined:false)[附录];slots.appendix }
  if named and s("signature") != none { align(right,slots.signature) }
}
