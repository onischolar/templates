#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  let blind-field(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:(..ns)=>if ns.pos().first()==0{[]}else{str(ns.pos().first())},number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:12pt,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set block(spacing:8.7pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:1):set heading(numbering:"1.")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:6pt,justify:false)
  show figure.caption:set block(width:100%,sticky:true)
  set table(stroke:(x:none,y:.5pt),inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:6pt)
  set footnote.entry(separator:line(length:100%,stroke:.5pt),clearance:12pt,gap:14.5pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:0pt)
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  set math.equation(numbering:"(1)")
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:16pt,sticky:true,align(center,{set par(first-line-indent:0pt,justify:false);text(size:17pt,meta.title)}))}
  let abstract()=if has(s("abstract")){
    heading(numbering:none)[Abstract]
    {set par(first-line-indent:0pt);s("abstract");parbreak()}
  }
  let ai()={
    let d=if not named and has(s("ai-declaration-blind")){s("ai-declaration-blind")}else{s("ai-declaration")}
    block(width:100%,above:3mm,below:8pt,{
      set par(first-line-indent:0pt,justify:false)
      [#strong[AI Statement:] #if has(d){d}else if g("no_ai_used",d:false){[No AI tools were used in producing this manuscript.]}]
    })
  }
  let people()=if named and authors.len()>0{
    block(width:100%,below:12pt,align(center,{set par(first-line-indent:0pt,justify:false);authors.map(a=>a.name).join(", ")}))
  }
  let affiliations()=if named{
    for a in authors{
      block(width:100%,above:6pt,below:6pt,{
        set par(first-line-indent:0pt)
        if authors.len()>1{strong(a.name);linebreak()}
        for u in aff(a){u;linebreak()}
        if has(a.at("email",default:"")){a.email;linebreak()}
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}
        if has(a.at("present_address",default:"")){linebreak();[Present address: #a.present_address]}
      })
    }
  }
  let references()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")) or has(s("ai-details")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);context block(width:100%,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    if has(s("appendix")){
      let c=s("appendix")
      if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
      c
    }
    if has(s("ai-details")) and g("ai_details_location",d:"appendix")=="appendix"{heading(level:1)[AI documentation];s("ai-details")}
  }
  let supplement()={
    set figure(numbering:"S1")
    section("supplementary",[Supplementary material])
    section("supporting-information",[Supporting information])
    if g("ai_details_location",d:"appendix")=="supplement"{section("ai-details",[AI documentation])}
  }
  if mode=="supplement"{title();supplement();references();return}
  if mode=="cover"{if named{title();people();affiliations();section("cover-letter",[Cover letter])};return}
  if mode=="main"{counter(page).update(0)}
  title()
  people()
  abstract()
  ai()
  if mode=="main" and (has(s("body")) or has(s("tables")) or has(s("figures")) or has(s("appendix")) or (has(s("ai-details")) and g("ai_details_location",d:"appendix")=="appendix")){pagebreak(weak:true)}
  counter(heading).update(0)
  if has(s("body")){s("body")}
  s("tables");s("figures");appendix()
  if named{
    section("acknowledgements",[Acknowledgements])
    section("funding",[Funding])
    if mode=="complete" or has(s("competing-interests")) or g("no_competing_interests",d:false){
      heading(numbering:none)[Conflicts of Interest]
      if has(s("competing-interests")){s("competing-interests")}else if g("no_competing_interests",d:false){[The authors declare no conflicts of interest.]}
    }
    affiliations()
  }
  if has(blind-field("data-availability")){heading(numbering:none)[Data availability];blind-field("data-availability");parbreak()}
  references()
  if mode=="complete" {
    if has(s("supplementary")) or has(s("supporting-information")) or (g("ai_details_location",d:"appendix")=="supplement" and has(s("ai-details"))){pagebreak(weak:true);supplement()}
    if named{section("cover-letter",[Cover letter])}
  }else if has(s("supplementary")) or has(s("supporting-information")) or (g("ai_details_location",d:"appendix")=="supplement" and has(s("ai-details"))){block(emph[Supplementary material is supplied separately.])}
}
