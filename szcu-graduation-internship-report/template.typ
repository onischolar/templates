#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let cw=(..latin-serif,..zh-serif)
  let paper=(paper:"a4",margin:(x:27.5mm,top:32mm,bottom:29mm))
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,first-line-indent:(amount:2em,all:true),justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:11pt,spacing:11pt,justify:false)
    v(9mm);align(center,text([毕业实习报告],font:zh-kai,size:48pt,weight:"bold",tracking:13pt))
    v(67mm)
    let rule(c)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),align(center,text(c,size:14pt)))
    align(center,block(width:96mm,{
      set text(size:14pt)
      grid(columns:(18mm,1fr),row-gutter:19pt,align:left+bottom,
        [学　院],rule(g("college")),[班　级],rule(if blind{""}else{g("class_name")}),
        [姓　名],rule(names.join("、")),[学　号],rule(if blind{""}else{g("student_id")}),[成　绩],rule([]))
    }))
    v(1fr)
    align(center,text(if g("date")!=""{g("date")}else{[二〇　　年　　月　　日]},size:14pt))
    v(25mm)
  })
  set page(paper:"a4",margin:(x:27mm,top:36mm,bottom:39mm),header:none,footer:none,
    background:place(top+left,dx:25.5mm,dy:33mm,rect(width:159mm,height:227.5mm,stroke:.48pt)))
  set heading(numbering:"1.1")
  show heading:h=>context{
    set par(leading:10pt,spacing:10pt,first-line-indent:0pt,justify:false)
    let seq=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    block(width:100%,sticky:true,above:11pt,below:6pt,text(seq+h.body,weight:if h.depth<=2{"bold"}else{"regular"}))
  }
  align(center,strong(meta.title))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  s("body")
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){heading([参考文献],numbering:none);render-bib(s("bibliography"),size:12pt,leading:10pt,entry-spacing:10pt)}
  if has("appendix"){heading([附录],numbering:none);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
}
