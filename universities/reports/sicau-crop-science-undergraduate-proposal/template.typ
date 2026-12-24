#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let x(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  set document(title:meta.title,author:ns)
  set page(paper:"a4",margin:(top:25mm,left:25mm,bottom:20mm,right:20mm),header:none,footer:none,numbering:none)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let s-title(t)=text(t,font:zh-sans,size:12pt,weight:"bold")
  let cell(t)=block({set par(first-line-indent:0pt);t})
  align(center,cell(text([本科毕业论文（设计）开题报告],font:zh-sans,size:18pt,weight:"bold")))
  v(12pt)
  let th(c)=align(center,cell(c))
  table(columns:(97fr,64fr,32fr,91fr,95fr,77fr,119fr),inset:(x:5pt,y:3pt),stroke:.7pt,align:left+horizon,
    table.cell(colspan:2,th([毕业论文（设计）题目])),table.cell(colspan:5,cell(meta.title)),
    th([选题类型]),table.cell(colspan:3,cell(g("topic_type"))),th([课题来源]),table.cell(colspan:2,cell(g("source"))),
    th([学　院]),table.cell(colspan:3,cell(p("college"))),th([专　业]),table.cell(colspan:2,cell(p("major"))),
    th([导　师]),table.cell(colspan:3,cell(p("advisor"))),th([职　称]),table.cell(colspan:2,cell(p("position"))),
    th([姓　名]),table.cell(colspan:2,cell(ns.join("、"))),th([年　级]),cell(p("grade")),th([学　号]),cell(p("student_id")))
  let framed(t,c)=block(width:100%,breakable:true,stroke:.55pt,inset:(x:7pt,y:8pt),{
    block(sticky:true,below:6pt,cell(s-title(t)))
    c
  })
  let label(i,t)=if g("topic_type")=="调研报告"{[#numbering("一、",i)#t]}else{[#i#h(.65em)#t]}
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if g("topic_type")=="调研报告"{numbering(("一、","（一）","1.").at(calc.min(a.len(),3)-1),a.last())}
    else{numbering("1.1",..a)}
  })
  show heading:it=>block(width:100%,above:8pt,below:5pt,sticky:true,cell(s-title(it)))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-sans+latin-serif,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(v=>v.func()==table.hline){
        table(columns:it.columns,align:it.align,inset:(x:3pt,y:4pt),stroke:none,
          table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.75pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  framed(label(1,[立题依据]),x("rationale"))
  framed(label(2,[研究的主要内容及预期目标]),slots.body)
  framed(label(3,[研究方案]),x("methods"))
  framed(label(4,[研究进度安排]),x("schedule"))
  framed(label(5,[参考文献]),{
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
  })
  if not blind{
    framed([导师意见],{x("advisor-opinion");v(15mm);align(right,cell([导师签名：　　　　　　　  年　　　月　　　日]))})
  }
}
