#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let data(k,private:false)={let x=meta.at(k,default:none);if x==none or (private and not named) {""}else{str(x)}}
 let txt(x,s:12pt,f:zh-serif)=text(font:f,size:s,top-edge:s,bottom-edge:0pt,[#x])
 let boxrow(x,h)=grid(columns:(1fr,0pt),align:center+horizon,x,box(width:0pt,height:h))
 let sign()=block(breakable:false,width:100%)[#pad(left:290.5pt,txt([签名：]))#v(33.3pt)#pad(left:241.5pt,txt([年　　月　　日]))]
 let rule=.5pt
 let frm(x)=block(above:0pt,below:0pt,breakable:true,x)
 set document(title:meta.title,author:authors)
 set page(paper:"a4",margin:(x:84.55pt,top:72pt,bottom:101pt),header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:7.4pt,spacing:7.4pt)
 v(8.5pt)
 align(center,txt([河南师范大学本科生毕业论文（设计）修改说明],s:16pt,f:zh-strong))
 v(38.2pt)
 frm(table(columns:(53.3pt,37.2pt,35.4pt,49.6pt,99.3pt,49.6pt,1fr),stroke:rule,inset:(x:5.5pt,top:0pt,bottom:7pt),align:center+horizon,
  table.cell(colspan:1,boxrow(txt([姓名]),39.5pt)),
  table.cell(colspan:2,txt(authors.join("、"))),
  txt([学号]),txt(data("student_id",private:true)),txt([专业]),txt(data("major",private:true)),
  table.cell(colspan:2,boxrow(txt([毕业论文题目]),35.7pt)),table.cell(colspan:5,align:left+horizon,txt(meta.title)),
 ))
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 let material={
  slots.body
  if slots.bibliography not in (none,[],[ ]) {
   block(sticky:true,txt([参考文献]))
   {(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5pt,entry-spacing:5pt)}}
  }
  if "appendix" in slots {slots.appendix}
 }
 frm(table(columns:(1fr,),stroke:rule,inset:(x:5.5pt,y:10.4pt),table.cell(align:left+top,breakable:true,block(breakable:true)[
  #txt([根据评审意见修改说明：])#parbreak()
  #if data("revision_summary")!="" {txt(data("revision_summary"));parbreak()}
  #material#v(1fr)
 ])))
 pagebreak(weak:true)
 set page(margin:(x:84.55pt,y:72pt))
 frm(table(columns:(1fr,),stroke:rule,inset:(x:5.5pt,y:10.4pt),
  table.cell(align:top+left,block(breakable:false)[#v(94.5pt)#sign()#v(10.9pt)]),
  table.cell(align:top+left,breakable:true,block(breakable:true)[
   #txt([指导教师意见：])#parbreak()
   #if data("advisor_opinion",private:true)!="" {txt(data("advisor_opinion",private:true));parbreak()}
   #v(198.7pt)#sign()#v(11.8pt)
  ]),
 ))
}
