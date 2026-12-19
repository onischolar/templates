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
  let ch=(..latin-serif,..zh-sans)
  let cf=(..latin-serif,..zh-fangsong)
  let tx(c,size:12pt,font:cf,weight:"regular")=text(c,size:size,font:font,weight:weight)
  let boldhead(c)=block(sticky:true,above:13pt,below:5pt,tx(c,font:cw,weight:"bold"))
  set page(paper:"a4",margin:(x:31.7mm,y:25.4mm),header:none,footer:none)
  set document(title:meta.title,author:names)
  set text(font:cf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  {
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,tx(meta.title,size:16pt,font:ch));v(20pt)
    if not blind{
      align(center,tx(names.join("、"),font:cw))
      if g("major")!="" or g("student_id")!=""{align(center,tx([（#g("major")　#g("student_id")）],font:cw))}
    }
    v(15pt)
    if has("abstract"){[#tx([摘　　要：],size:14pt,font:ch)#s("abstract")]}
    if meta.keywords_list.len()>0{parbreak();[#tx([关键词：],size:14pt,font:ch)#meta.keywords_list.join("；")]}
  }
  v(16pt)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let d=h.depth
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let num=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    block(sticky:true,above:12pt,below:6pt,width:100%,align(if d==1{center}else{left},
      tx(num+h.body,size:if d==1{14pt}else{12pt},font:if d==1{ch}else{cf},weight:"bold")))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
    boldhead([参考文献]);render-bib(s("bibliography"),size:10.5pt,leading:3.5pt,entry-spacing:3.5pt)
  }
  if has("appendix"){boldhead([附录]);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  if not blind and has("acknowledgements"){boldhead([致谢]);s("acknowledgements")}
}
