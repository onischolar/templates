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
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:22mm),header:none,footer:none,numbering:none)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let s-title(t)=text(t,font:zh-sans,size:12pt,weight:"bold")
  let cell(t)=block({set par(first-line-indent:0pt);t})
  align(center,cell(text([毕业论文（设计）开题报告],font:zh-sans,size:18pt,weight:"bold")))
  v(12pt)
  table(columns:(auto,1fr,auto,1fr,auto,1fr),inset:6pt,stroke:.6pt,align:left+top,
    cell([姓名]),cell(ns.join("、")),cell([准考证号]),cell(p("student_id")),cell([专业]),cell(p("major")),
    cell([论文题目：]),table.cell(colspan:5,cell(meta.title)))
  let framed(t,c)=block(width:100%,breakable:true,stroke:.55pt,inset:(x:7pt,y:8pt),{
    block(sticky:true,below:6pt,cell(s-title(t)))
    c
  })
  set heading(numbering:"1.1")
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
  framed([开题申请：],{
    slots.body
    if slots.bibliography not in (none,[]){v(8pt);cell(s-title([参考文献]));render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)}
  })
  if not blind{
    pagebreak(weak:true)
    framed([指导教师意见：],{x("advisor-opinion");v(30mm);align(right,cell([指导教师签名：（电子签名）　　　年　　月　　日]))})
  }
}
