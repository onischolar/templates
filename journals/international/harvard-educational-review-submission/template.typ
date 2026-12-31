#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong(it.body).#h(.3em)]
  show heading.where(level:5):it=>[#strong(emph(it.body)).#h(.3em)]
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(left,[
      #strong[#c.supplement#if n!=none{[ #n]}]
      #linebreak()
      #emph(c.body)
    ]))
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let sect(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let ident()=if named{
    set par(first-line-indent:0pt)
    let corr=authors.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.position(a=>has(a.at("email",default:"")))}
    for (i,a) in authors.enumerate(){
      block(width:100%,align(center,a.name))
      for u in a.at("affiliation_list",default:()){block(width:100%,align(center,u.name))}
      for x in (a.at("email",default:""),a.at("address",default:""),a.at("orcid",default:"")){if has(x){block(width:100%,align(center,x))}}
      if i==corr{block(width:100%,align(center,[Corresponding author]))}
    }
  }
  let abs()={
    if present("abstract"){heading(numbering:none,[Abstract]);block(width:100%,{set par(first-line-indent:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block(width:100%,[#emph([Keywords:]) #meta.keywords_list.join(", ")])}
  }
  let declarations()={
    if named{sect([Acknowledgments],"acknowledgements");sect([Funding],"funding");sect([Author contributions],"author-contributions");sect([Author note],"author-note")}
    sect([Competing interests],if named{"conflicts"}else{"conflicts-blind"})
    sect([Data availability],if named{"data-availability"}else{"data-availability-blind"})
    let ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if present(ai){sect([AI disclosure],ai)}
    else if g("ai_not_used",d:false){heading(numbering:none,[AI disclosure]);[The authors report no use of generative AI.]}
    sect([Notes],"notes")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  if mode=="title"{
    title();ident()
    if has(g("word_count")){block(width:100%,align(center,[Word count: #g("word_count")]))}
  }else if mode=="abstract"{title();abs()}
  else if mode=="supplement"{title();heading(numbering:none,[Supplementary material]);s("supplement");refs()}
  else{
    title();ident();abs()
    oni-run-in-headings(s("body"))
    s("figures");s("tables")
    if has(g("word_count")){block(width:100%,[Word count: #g("word_count")])}
    declarations();refs()
    if present("appendix"){{
      let unit=[Appendix]
      set heading(numbering:(..n)=>if n.pos().len()==1{[#unit #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:unit)
      counter(heading).update(0)
      oni-run-in-headings(s("appendix"))
    }}
    if mode=="complete"{sect([Supplementary material],"supplement")}
    else if present("supplement"){block(width:100%,[Supplementary material is supplied as a separate file.])}
  }
}
