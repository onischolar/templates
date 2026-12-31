#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let target=meta.at("target_journal",default:"pil")
  let jgs=target=="jgs"
  let mae=target=="mae"
  let jcat=target=="jcat"
  let modern=jgs or mae
  let venue=if jcat{"Journal of Child & Adolescent Trauma"}else if mae{"Motivation and Emotion"}else if jgs{"Journal of Gambling Studies"}else{"Psychological Injury and Law"}
  set document(title:meta.title,author:people.map(a=>a.name))
  let running=meta.at("running_title",default:"")
  set page(paper:"us-letter",margin:1in,header-ascent:.5in,header:context{set align(left);if has(running){if target=="pil" and counter(page).get().first()==1{[Running head: ]};upper(running)};h(1fr);counter(page).display("1")},footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):h=>if modern{emph(h)}else{strong([#h.body. ])}
  show heading.where(level:4):h=>if modern{strong([#h.body. ])}else{strong(emph([#h.body. ]))}
  show heading.where(level:5):h=>if modern{strong(emph([#h.body. ]))}else{text(weight:"regular",style:"italic",[#h.body. ])}
  set footnote(numbering:"1")

  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:if mae{[Figure]}else{[Fig.]})
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("fudan-table-note").update(0)
    {
      show footnote:f=>{
        counter("fudan-table-note").step()
        context{let mark=numbering("a",counter("fudan-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<fudan-table-note>]}
      }
      body
    }
    context{for m in query(selector(<fudan-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show footnote.entry:e=>context{if not query(<fudan-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let above=p.above or mae
    let captions={p.words;if p.number!=none{if mae{block(width:100%,sticky:true,strong(p.number));block(width:100%,sticky:true,emph(p.title))}else{block(width:100%,sticky:p.above,[#strong(p.number) #p.title])};if p.translated!=none{block(p.translated)}}else{p.captions}}
    if above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,{set par(first-line-indent:0pt);align(center,text(size:12pt,weight:"bold",meta.title))})}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let cover()=if named{section("Cover letter","cover-letter");section("Suggested reviewers","suggested-reviewers");section("Excluded reviewers","excluded-reviewers")}
  let abstract()=if present("abstract") or ((jgs or jcat) and has(meta.at("trial_registration",default:""))){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract");parbreak();if (jgs or jcat) and has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}}}
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let declarations()={
    let pairs=(("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("AI use declaration","ai-declaration"))
    {
      heading(numbering:none)[Declarations]
      for (label,k) in pairs{let key=if named{k}else{k+"-blind"};if k in ("conflicts","funding") or (k=="data-availability" and meta.at("article_type",default:"research")=="research"){heading(numbering:none,label);s(key);parbreak()}else{section(label,key)}}
    }
  }
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note");section("Consent to participate","consent-participate");section("Consent to publish","consent-publication");section("Code availability","code-availability")};abstract();if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])};declarations();return}
  if mode=="cover"{title();identity();cover();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  title()
  identity()
  section("Title note",if named{"source-note"}else{"source-note-blind"})
  if named{section("Acknowledgements","acknowledgements");section("Author note","author-note");declarations();section("Consent to participate","consent-participate");section("Consent to publish","consent-publication");section("Code availability","code-availability");if mode=="complete"{cover()}else if ("cover-letter","suggested-reviewers","excluded-reviewers").any(present){block[Cover letter and reviewer details are supplied separately.]}}
  if (mae or (named and people.len()>0)) and present("abstract"){pagebreak(weak:true)}
  abstract()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  if present("abstract") and present("body"){pagebreak(weak:true);title()}
    oni-run-in-headings(s("body"),levels:if modern{(4,5)}else{(3,4,5)});s("figures");s("tables")
  let appendix()=if present("appendix"){
    if mae or jcat{
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        if mae{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
        block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong([Appendix #counter(heading).display(h.numbering)#linebreak()#h.body])))
      }
      if mae{set figure(numbering:n=>numbering("A",counter(heading).get().first())+str(n));oni-run-in-headings(s("appendix"),levels:(4,5))}else{oni-run-in-headings(s("appendix"),levels:(3,4,5))}
    }else{{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  }
  if not mae and not jcat{appendix()}
  if not named{declarations()}
  section("Additional notes","notes")
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if mae or jcat{appendix()}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
