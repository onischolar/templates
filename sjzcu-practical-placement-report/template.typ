#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let who = if named { meta.authors.map(a => a.name) } else { () }
  let field(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let cn = latin-serif.slice(0,2) + zh-serif + latin-serif
  let sans = zh-sans + latin-sans
  let school = [石家庄学院]
  let nth(..seq) = {
    let p = seq.pos()
    let k=p.last()
    if p.len()==1 { [#numbering("一",k)、] }
    else if p.len()==2 { [（#numbering("一",k)）] }
    else if p.len()==3 { [#k.] }
    else { [（#k）] }
  }
  let r(label,value) = (label,[#value])
  let gridform(data) = grid(columns: (auto,1fr), row-gutter: 8pt, column-gutter: 6pt,
    align: (right, left), ..data.map(pair => (pair.first(), block(width: 100%,
      stroke: (bottom: .4pt), inset:(bottom:2pt), pair.last()))).flatten())
  set document(title: meta.title, author: who)
  set page(paper: "a4", margin: 25mm)
  set text(font:cn, size:12pt, top-edge:1em, bottom-edge:0pt, lang:"zh", region:"CN")
  set par(leading:8pt, spacing:8pt, first-line-indent:(amount:2em,all:true), justify:true)
  set heading(numbering:nth)
  show heading: set text(font: cn, size: 12pt, weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show heading.where(level:1): set text(font: sans, size:12pt)
  show heading.where(level:2): set text(size: 12pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:cn,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table: set par(first-line-indent:0pt)
  show table: set text(font:cn,size:10.5pt)
  if named and field("cover_pdf") != "" { oni-embed-pdf-pages(field("cover_pdf")) }
  else {
    align(center, {
      set par(first-line-indent: 0pt, justify: false)
      v(.8fr)
      block(text(font:cn,size:26pt,weight:"bold",school))
      v(7mm)
      block(text(font:sans,size:24pt,weight:"bold")[实　习　报　告])
      v(.75fr)
      let labels = {
        (r([姓　名：],who.join("、")),r([学　号：],if named{field("student_no")}else{""}),r([学　院：],field("department")),
         r([专　业：],field("major")),r([班　级：],field("group")),r([指导教师：],if named{field("supervisor")}else{""}),
         r([教师职称：],if named{field("supervisor_rank")}else{""}))
      }
      block(width: 116mm,gridform(labels))
      v(.5fr)
    })
  }
  {
    pagebreak(weak:true)
    if named {
      if field("review_pdf") != "" { oni-embed-pdf-pages(field("review_pdf")) }
      else {
        align(left, text(size:14pt,weight:"bold")[〖指导教师评语〗])
        if s("review") != none { slots.review }
        v(1fr)
        align(left,[评定成绩（等级制）：#field("result")])
        align(right,[指导教师签名：])
        align(right,[年　　月　　日])
      }
      pagebreak(weak:true)
    }
    if s("overview") != none or field("placement_date") != "" or (named and field("placement") != "") {
      align(center, text(font:cn,size:16pt,weight:"bold")[实　习　基　本　情　况])
      gridform((r([实习单位：],if named{field("placement")}else{""}),r([实习时间：],field("placement_date"))))
      v(6pt)
      if s("overview") != none { slots.overview }
      pagebreak(weak:true)
    }
  }
  pagebreak(weak:true)
  align(center,text(size:18pt,font:cn,weight:"bold",meta.title))
  slots.body
  if slots.at("bib_entries",default:()).len() > 0 and "bibliography" in slots {
    heading(numbering:none,outlined:false)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if s("appendix") != none { heading(numbering:none,outlined:false)[附录];slots.appendix }
}
