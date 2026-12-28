#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let mode = g("output")
 let cover = mode!="manuscript"
 let text-body=mode!="author-page"
 let authors=if meta.is_blind{()}else{meta.authors}
 let pair(k,a)=g(k).split("\n").map(l=>l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),""))).find(x=>x.len()==2 and x.first()==a)
 let val(k,a)={
  let r=pair(k,a);if r==none{""}else{r.last()}
 }
 let u(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.name}
 let row(c,n:12pt,a:left,above:0pt,below:0pt,sticky:false,lead:6pt,j:false)=block(width:100%,above:above,below:below,sticky:sticky,{
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:j)
  align(a,text(size:n,c))
 })
 let ident(a)={
  let aff=a.affiliation_list.map(u).filter(ok).dedup().join("; ")
  let em=if ok(val("author_emails",a.name)){val("author_emails",a.name)}else{a.at("email",default:"")}
  let o=if ok(val("author_orcids",a.name)){val("author_orcids",a.name)}else{a.at("orcid",default:"")}
  row(strong(a.name),n:11pt,a:center,above:7pt,sticky:true,lead:1pt)
  if ok(aff){row([( #aff )],n:11pt,a:center,lead:1pt)}
  if ok(em){row([( #link("mailto:"+em,em) )],n:11pt,a:center,lead:1pt)}
  if ok(o){let url=if o.starts-with("https://"){o}else{"https://orcid.org/"+o};row([ORCID: #link(url,o)],n:11pt,a:center,lead:1pt)}
 }
 let ttl(t)=row(strong(t),n:16pt,a:center,lead:8pt,above:6pt,below:11pt,sticky:true)
 let sep()=block(width:100%,above:9pt,below:9pt,line(length:100%,stroke:.55pt))
 let label(t)=row(strong(t),above:10pt,below:5pt,sticky:true)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(top:70.85pt,bottom:70.85pt,x:85.05pt),footer:none)
 set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:0pt)
 show footnote.entry:set text(size:10pt)
 show footnote.entry:set par(leading:1pt,spacing:1pt)
 show quote.where(block:true):q=>pad(left:1in,row(q.body,n:10pt,lead:1pt,j:true))
 if cover{
  row(image("cpublica-wordmark.jpeg",width:102pt,height:68.25pt,alt:"Comunicação Pública"),a:center,below:8pt,sticky:true)
  block(width:100%,stroke:.5pt,inset:9pt,below:9pt,{
   ttl(meta.title)
   for a in authors{ident(a)}
  })
  let any-bio=authors.any(a=>ok(val("author_bios",a.name)))
  if any-bio{
   block(width:100%,stroke:.5pt,inset:9pt,below:7pt,{
    for a in authors{let v=val("author_bios",a.name);if ok(v){row([#strong(a.name) (short bio): #v],j:true,below:7pt)}}
   })
  }
  if ok(g("contributions")){label([Author contributions]);row(g("contributions"),j:true)}
  if ok(g("funding")){label([Funding]);row(g("funding"),j:true)}
  if ok(s("acknowledgements")){label([Acknowledgements]);row(s("acknowledgements"),j:true)}
 }
 if cover and text-body{pagebreak(weak:true);counter(page).update(1)}
 if text-body{
  set page(footer:context row(counter(page).display("1"),n:10pt,a:right,lead:1pt))
  let front=ok(s("abstract")) or ok(g("title_pt")) or ok(g("abstract_pt")) or ok(g("keywords_pt")) or meta.keywords_list.len()>0
  ttl(meta.title)
  if not meta.is_blind and mode=="manuscript"{for a in authors{ident(a)}}
  if ok(s("abstract")){row([#strong[Abstract (EN):] #s("abstract")],n:11pt,lead:5.5pt,j:true)}
  if meta.keywords_list.len()>0{row([#strong[Keywords:] #meta.keywords_list.join("; ")],above:4pt)}
  if ok(g("title_pt")){ttl(g("title_pt"))}
  if ok(g("abstract_pt")){row([#strong[Resumo (PT):] #g("abstract_pt")],n:11pt,lead:5.5pt,j:true)}
  if ok(g("keywords_pt")){row([#strong[Palavras-chave:] #g("keywords_pt")],above:4pt)}
  if ok(g("thesis_note")){row(g("thesis_note"),n:10pt,above:9pt,j:true)}
  if front{sep();pagebreak(weak:true)}
  set heading(numbering:"1.1")
  show heading:hd=>context{
    let pre=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#if hd.level==1{[.]} ]}
    row(strong(pre+hd.body),n:if hd.level==1{14pt}else{12pt},above:12pt,below:6pt,sticky:true)
  }
  show figure:f=>{
   show block.where(above:.35em):b=>{
    let x=if b.body.func()==align{align(center,b.body.body)}else{b.body}
    v(.35em)
    block(width:100%,above:0pt,x)
   }
   f
  }
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:13pt,below:13pt)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context row([#strong[#c.supplement #c.counter.display(c.numbering)]#if c.body!=[]{[: #c.body]}],a:center,above:5pt,below:5pt,sticky:true)
  show table:set par(leading:2pt,spacing:6pt,first-line-indent:0pt,justify:false)
  show table.cell:set align(left+top)
  if ok(s("body")){
    set par(spacing:14pt)
    let content-body=s("body")
    let unnumbered-parent=false
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading{
        if item.depth==1{unnumbered-parent=item.body in ([Introduction],[Conclusion],[Conclusions],[References])}
        if unnumbered-parent{{set heading(numbering:none);item}}else{item}
      }else{item}
    }}
  if ok(s("bibliography")){
   sep()
   row([REFERENCES],above:7pt,below:5pt,sticky:true)
   render-bib(s("bibliography"),size:11pt,leading:1pt,hanging-indent:.5in,entry-spacing:1pt)
  }
  if ok(s("appendix")){set par(spacing:14pt);s("appendix")}
 }
}