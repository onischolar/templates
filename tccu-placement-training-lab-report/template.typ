#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a => a.name)} else {()}
  let g(k) = meta.at(k, default:"")
  let s(k) = slots.at(k, default:none)
  let song = latin-serif.slice(0,2)+zh-serif+latin-serif
  let fangsong = zh-fangsong+latin-serif
  let kai = zh-kai+latin-serif
  let hei = zh-sans+latin-sans
  let n(..a) = { let p=a.pos();let k=p.last()
    if p.len()==1 {[#numbering("一",k)、]} else if p.len()==2 {[（#numbering("一",k)）]} else if p.len()==3 {[#k.]} else {[（#k）]}
  }
  set document(title:meta.title, author:names)
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm))
  set text(size:14pt,font:fangsong,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:4pt,spacing:4pt,first-line-indent:(amount:2em,all:true))
  set heading(numbering:n)
  show heading: set text(font:fangsong,size:14pt)
  show heading: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show heading: h => block(inset:(left:28pt),h)
  show heading.where(level:1): set text(font:hei,size:14pt,weight:"bold")
  show heading.where(level:1): set block(above:9pt)
  show heading.where(level:2): set text(font:kai,size:14pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:song,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt)
  show table: set text(size:10.5pt)
  align(center,{
    set text(font:song)
    set par(first-line-indent:0pt)
    image("school-name.png",width:140mm)
    v(.45fr)
    block(text(font:hei,size:24pt,weight:"bold")[实习（实训、实验）报告])
    v(.6fr)
    let vfy = (
      ([课 程 名 称：],g("course")),
      ([姓 名　学 号：],if named {names.join("、")+"　"+g("student_no")} else {""}),
      ([专 业　班 级：],g("major")+"　"+g("group")),
      ([所 在 学 院：],g("department")),
      ([指导教师及职称：],if named {g("supervisor")+"　"+g("supervisor_rank")} else {""}),
    )
    block(width:120mm,grid(columns:(auto,1fr),row-gutter:12pt,align:(left,left),..vfy.map(x => (x.first(),
      block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),x.last()))).flatten()))
    v(11mm)
    [#g("date")]
    v(.5fr)
  })
  pagebreak(weak:true)
  align(center,text(font:song,weight:"bold",size:16pt,meta.title))
  let section(l,c)=if c!=none { heading(level:1)[#l]; c }
  section([实习实训基本情况],s("overview"))
  section([实习实训任务及内容],s("tasks"))
  section([实习实训成果],s("results"))
  section([实习实训总结与反思],s("reflection"))
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) { section([参考文献],render-bib(slots.bibliography,size:14pt,leading:4pt,entry-spacing:4pt)) }
  section([附录],s("appendix"))
}
