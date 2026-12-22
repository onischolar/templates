#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let title=m("title")
  let margins=(left:30mm,right:25mm,top:25mm,bottom:25mm)
  let leading=7.5pt
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let print(x,font:zh-serif,size:12pt,weight:"regular")=text(x,font:latin-serif+font,size:size,weight:weight)
  let kai(x,size:18pt,weight:"regular")=text(x,font:zh-kai,size:size,weight:weight)
  let hei(x,size:16pt)=text(x,font:zh-sans,size:size,weight:"bold")
  let br()=pagebreak(weak:true)
  set document(title:title,author:names)
  set text(font:latin-serif+zh-serif,lang:"zh",size:12pt,top-edge:.9em,bottom-edge:-.1em)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:leading,spacing:leading)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      #v(25pt)
      #mid(print([珠海科技学院],size:42pt))
      #v(77pt)
      #mid(print([毕 业 论 文],size:42pt,weight:"bold"))
      #v(75pt)
      #pad(x:2pt)[#mid(kai(title,size:24pt,weight:"bold"))]
      #v(2fr)
      #let klabel(..a)=grid(columns:(48pt,48pt,48pt,42pt),align:left+horizon,..a.pos().map(x=>kai(x)))
      #let row(k,v)=grid(columns:(186pt,1fr),align:(left+top,left+top),k,kai(v))
      #pad(left:41pt,right:27pt)[
        #for (i,(k,value)) in ((klabel([学],[],[],[院：]),m("college")),(klabel([专],[业],[名],[称：]),m("major")),(klabel([学],[生],[姓],[名：]),names.join("、")),(klabel([学],[],[],[号：]),str(m("student_id"))),(kai([指导教师姓名 职称：]),[#m("supervisor")#h(.5em)#m("supervisor_title")])).enumerate(){
          row(k,value)
          if i < 4{v(10pt)}
        }
      ]
      #v(1fr)
      
      #mid(text([完成日期：#if has(m("completion_date")){m("completion_date")}else{[20　年　月　日]}],font:zh-sans,size:14pt))
      #v(34pt)
    ]
  }
  let fm=<zcst-front>
  let bm=<zcst-body>
  let hdr=<zcst-chapter>
  let fm-page()=query(fm).first().location().page()
  let bm-page()=query(bm).first().location().page()
  let folio(p)=if p>=bm-page(){str(p - bm-page() + 1)}else if p>=fm-page(){numbering("I",p - fm-page() + 1)}else{""}
  set page(footer-descent:0pt,footer:place(bottom,dy:-48pt,context block(width:100%,mid(print(folio(here().page()),size:9pt)))))
  [#metadata(none)<zcst-front>]
  let heading-center(x)=block(width:100%,sticky:true,above:0pt,below:19.5pt,mid(hei(x)))
  if has(s("abstract")){
    v(23pt)
    heading-center([摘　要])
    s("abstract")
    if has(m("keywords")){
      v(19.5pt)
      plain([#print([关键词：],weight:"bold")#m("keywords").replace(regex("[,，;；]\\s*"),"；")])
    }
    br()
  }
  if has(s("abstract-en")){
    v(23pt)
    block(width:100%,sticky:true,above:0pt,below:19.5pt,mid(print([ABSTRACT],font:latin-serif,size:16pt,weight:"bold")))
    {set text(font:latin-serif);s("abstract-en")}
    if has(m("keywords_en")){
      let words=m("keywords_en").split(regex("[,，;；]\\s*")).filter(x=>x!="").map(x=>upper(x.first())+x.slice(x.first().len()))
      v(19.5pt)
      plain([#print([Key words: ],font:latin-serif,weight:"bold")#words.join("; ")])
    }
    br()
  }
  let nfmt(..ns)=ns.pos().map(str).join(".")
  let head-num(it)=if it.numbering==none{[]}else{context {numbering(nfmt,..counter(heading).at(it.location()))+h(.6em)}}
  if m("toc",d:true)!=false{
    v(23pt)
    heading-center([目　录])
    {
      show outline.entry:it=>context{
        let hd=it.element
        let dest=query(hdr).find(m=>m.value.source==hd.location())
        let dest=if dest==none{hd.location()}else{dest.location()}
        block(width:100%,above:0pt,below:7.5pt,plain(link(dest,[
          #h((hd.level - 1)*12pt)#head-num(hd)#hd.body
          #h(3pt)#box(width:1fr,repeat([.],gap:1pt))#h(3pt)#folio(dest.page())
        ])))
      }
      outline(title:none,depth:3)
    }
    br()
  }
  [#metadata(none)<zcst-body>]
  set heading(numbering:nfmt)
  show heading:it=>{
    let lvl=it.level
    if lvl==1{
      if it.numbering!=none {context{if counter(heading).at(it.location()).first() > 1 {br()}}}
      v(17pt)
      heading-center([
        #context[#metadata((source:it.location(),idx:if it.numbering==none{0}else{counter(heading).at(it.location()).first()}))<zcst-chapter>]
        #head-num(it)#it.body
      ])
    }else{
      block(width:100%,sticky:true,above:19pt,below:12pt,plain(hei([#head-num(it)#it.body],size:if lvl <= 3{14pt}else{12pt})))
    }
  }
  let tab=figure.where(kind:table)
  let pic=figure.where(kind:image)
  let eq=math.equation.where(block:true)
  let precedes(a,b)=a.page < b.page or (a.page==b.page and (a.y < b.y or (a.y==b.y and a.x < b.x)))
  let n-at(sel,n,pos)={
    let h=query(hdr).filter(o=>o.value.idx > 0 and precedes(o.location().position(),pos)).at(-1,default:none)
    let idx=if h==none{1}else{h.value.idx}
    let base=if h==none{0}else{query(sel).filter(o=>precedes(o.location().position(),h.location().position())).len()}
    [#(idx)-#(n - base)]
  }
  show figure:set align(center)
  show figure.where(kind:table):set figure(numbering:n=>n-at(tab,n,here().position()),supplement:[表])
  show figure.where(kind:image):set figure(numbering:n=>n-at(pic,n,here().position()),supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:latin-serif+zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#n-at(eq,n,here().position()))],number-align:right+horizon)
  set table(stroke:(x,y)=>(top:if y==0{1pt}else if y==1{.6pt}else{none}),align:center+horizon)
  let done=(x,y)=>none
  show table:t=>if t.stroke==done{t}else{context{
    let first=here().position()
    let old=t.children.find(x=>x.func()==table.header)
    if old==none{block(breakable:true,stroke:(bottom:1pt),t)}else{
      let later=context{
        if here().page() > first.page{
          let f=query(tab).filter(u=>not precedes(first,u.location().position())).at(-1,default:none)
          if f!=none{
            let pos=f.location().position()
            let n=counter(tab).at(f.location()).first()
            block(above:0pt,below:0pt,inset:(bottom:3pt),width:100%,align(right,plain(print([续表 #n-at(tab,n,pos)],size:10.5pt))))
          }
        }
      }
      let hd=table.header(table.cell(colspan:t.columns.len(),inset:(x:1pt,y:0pt),stroke:none,later),table.hline(stroke:1pt),..old.children,table.hline(stroke:.6pt),repeat:true)
      table(columns:t.columns,align:t.align,inset:t.inset,stroke:done,..t.children.map(x=>if x==old{hd}else{x}),table.hline(stroke:1pt))
    }
  }}
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set footnote.entry(clearance:6pt,separator:line(length:33%,stroke:.5pt))
  show footnote.entry:set text(size:9pt)
  s("body")
  let part(l,x)={br();heading(numbering:none,l);x}
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading))}
  if not blind and has(s("acknowledgements")){part([致　谢],s("acknowledgements"))}
  if has(s("appendix")){part([附录],{set heading(numbering:none,outlined:false);s("appendix")})}
}
