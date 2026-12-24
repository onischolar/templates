#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let base-font=(..zh-serif,..latin-serif)
  let pg=(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
  set page(..pg)
  set document(title:meta.title,author:names)
  set text(font:base-font,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.1pt,spacing:5.1pt)
  set heading(numbering:(..n)=>{
    let v=n.pos();let a=v.last()
    if v.len()==1{numbering("一、",a)}else if v.len()==2{numbering("（一）",a)}
    else if v.len()==3{numbering("1.",a)}else{numbering("（1）",a)}
  })
  show heading.where(level:1): set text(font:base-font,size:14pt,weight:"bold")
  show heading.where(level:1): set block(above:15.6pt,below:15.6pt)
  show heading.where(level:2): set text(font:base-font,size:12pt,weight:"bold")
  if not meta.is_blind{
    page(..pg,{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(center,image("wordmark.jpeg",width:299.4pt));v(25pt)
      align(center,text(size:26pt,font:zh-sans,weight:"bold",[
        #if g("practice_unit")!=""{[赴#g("practice_unit")#linebreak()]}
        专业实践总结报告
      ]))
      v(49pt)
      let labels=([姓　　名],[学　　号],[校内导师],[企业导师],[研究方向],[类别（领域）],[学　　院],[实践时间])
      let dates=if g("start_date")=="" and g("end_date")==""{[　　　　　至　　　　]}else{[#g("start_date") 至 #g("end_date")]}
      let values=(names.join("、"),g("student_id"),g("advisor"),g("company_advisor"),g("directions"),g("discipline"),g("college"),dates)
      align(center,table(columns:(100.4pt,231pt),rows:(42.55pt,),stroke:.5pt,inset:(y:6pt,x:4pt),align:(center+horizon,left+horizon),
        ..labels.zip(values).map(((l,x))=>(text(l,size:14pt,weight:"bold"),text(x,size:14pt,font:if l==[实践时间]{zh-fangsong}else{base-font}))).flatten()))
    })
  }
  context if query(heading.where(level:1,outlined:true)).len()>0{
    align(center,text([目录],size:18pt,font:base-font,weight:"bold"))
    show outline.entry: it=>link(it.element.location(),block(above:15.6pt,below:15.6pt,text([#it.prefix()#it.body()],size:14pt,weight:"bold")))
    outline(depth:1,title:none,indent:0pt)
    pagebreak(weak:true)
  }
  align(center,text(meta.title,size:16pt,weight:"bold"));v(12pt)
  slots.body
  if slots.bibliography not in (none,[]) {heading(level:1,numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography)}
  if "appendix" in slots{heading(level:1,numbering:none,outlined:false)[附件];slots.appendix}
}
