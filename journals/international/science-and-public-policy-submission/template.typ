#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let article=g("article_type",d:"article")
  let title-text=if article=="perspective" and has(meta.title) and not lower(number-text(meta.title)).starts-with("perspectives:"){[Perspectives: #meta.title]}else{meta.title}
  let lead=15.6pt
  set document(title:title-text,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show underline:e=>emph(e.body)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:5pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show image.where(alt:none):set image(alt:"Figure")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let alt-values(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let kids=c.at("children",default:())
    if c.has("body"){kids.push(c.body)}
    kids.map(alt-values).flatten()
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==image{
      p.body;p.words;p.captions
      let all=alt-values(p.body)
      let a=all.filter(v=>has(v) and number-text(v)!=number-text(p.title) and number-text(v)!="Figure").dedup()
      if a.len()>0{block(width:100%,[Alt text: #a.join("; ")])}
      if a.len()==0 or all.any(v=>not has(v) or number-text(v)==number-text(p.title) or number-text(v)=="Figure"){block(width:100%,[Alt text: A meaningful image description is required.])}
      if p.note!=none{block(p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title(t:title-text)=if has(t){
    block(width:100%,below:lead,sticky:true,align(center,strong(t)))
  }
  let ident()=if named and authors.len()>0{
    let corr=authors.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.position(a=>has(a.at("email",default:"")))}
    if corr==none{corr=0}
    let info=authors.map(a=>(a.name,a.affiliation_list.map(u=>u.at("name",default:"")).join("; "),a.at("present_address",default:""),a.at("orcid",default:"")).filter(has).join(", ")).join("; ")
    let selected=authors.at(corr)
    let addr=(selected.at("address",default:""),selected.at("email",default:""),selected.at("phone",default:"")).filter(has).join(", ")
    block(width:100%,align(center,[#authors.map(a=>a.name).join(", ")#footnote(numbering:n=>"*",[
      #info.
      #if has(addr){[ Correspondence: #selected.name, #addr.]}
      #if present("author-note"){[ #s("author-note")]}
    ])]))
    counter(footnote).update(0)
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):h=>block([Appendix #counter(heading).display("A") #h.body])
    s("appendix")
  }}
  let front()={
    if article=="perspective" and has(title-text){
      title(t:[#title-text#footnote(numbering:n=>"†",[Perspectives papers are reviewed by the editors and are not reviewed by independent referees.])])
      counter(footnote).update(0)
    }else{title()}
    ident()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  }
  let statements()={
    if named{section("Acknowledgements","acknowledgements");section("Funding","funding")}
    section("Conflicts of interest",safe("conflicts"))
    section("Ethics approval",safe("ethics"))
    if present(safe("data-availability")){section("Data availability",safe("data-availability"))}
    else if present("body"){heading(numbering:none)[Data availability]}
    section("AI use",safe("ai-declaration"))
  }
  let body()={
    let b=s("body")
    let a=s(safe("ai-methods"))
    if not has(a){b}
    else if not has(b){a}
    else{
      let kids=b.at("children",default:(b,))
      let idx=kids.position(h=>h.func()==heading and lower(number-text(h.body)).contains("method"))
      if idx==none{b;section("AI-assisted methods",safe("ai-methods"))}
      else{kids.slice(0,idx+1).join();block([#strong[AI-assisted methods:] #a]);kids.slice(idx+1).join()}
    }
    s("figures");s("tables")
  }
  if mode=="title"{title();ident();if has(g("word_count")){block([Word count: #g("word_count")])};statements()}
  else if mode=="cover"{
    title(t:[Cover letter]);ident();s(safe("cover-letter"))
    if named{section("Related manuscripts","related-manuscripts")}
    section("AI declaration",safe("ai-declaration"));section("AI-assisted methods",safe("ai-methods"))
  }
  else if mode=="supplement"{title(t:[Supplementary data]);appendix();s("supplement");refs()}
  else{
    front();body();statements();refs()
    if mode=="complete"{appendix();section("Supplementary data","supplement");if named{section("Cover letter","cover-letter");section("Related manuscripts","related-manuscripts")}}
    else if present("appendix") or present("supplement"){block([Appendices and supplementary material are supplied as online supplementary data.])}
    if mode!="complete" and named and (present("cover-letter") or present("related-manuscripts")){block([The cover letter and related-manuscript information are supplied separately.])}
  }
}
