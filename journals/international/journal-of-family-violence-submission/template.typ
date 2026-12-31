#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let venue="Journal of Family Violence"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  set footnote(numbering:"1")

  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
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
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()={
    if has(meta.title){block(width:100%,below:15.6pt,text(size:14pt,weight:"bold",meta.title))}
    if meta.at("article_type",default:"research")=="brief"{block[Brief Report]}
  }
  let identity()=if named{
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let cover()=if named{block((research:"Full-length Article",brief:"Brief Report",review:"Systematic Review and/or Meta-Analysis",letter:"Letter to the Editor").at(meta.at("article_type",default:"research"),default:"Full-length Article"));section("Cover letter","cover-letter");section("Previous presentation","previous-presentation");section("Parent study","parent-study");section("Special issue","special-issue");section("Suggested reviewers","suggested-reviewers");section("Excluded reviewers","excluded-reviewers")}
  let abstract()={
    let fields=(("Purpose","abstract-purpose"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    if present("abstract") or fields.any(p=>present(p.at(1))){heading(numbering:none)[Abstract];s("abstract");for (label,k) in fields{block(width:100%,[#strong(label): #s(k)])}}
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    let keys=meta.at("reviewed_reference_keys",default:"").split(regex("\\s*;\\s*")).filter(k=>k!="")
    if meta.at("article_type",default:"research")=="review" and keys.len()>0{
      s("bib_manual")
      let entries=slots.at("bib_entries",default:()).map(e=>if e.key in keys{(..e,body:[#text("*")#e.body])}else{e})
      oni-bib-default(mode:"hanging",entries:entries,leading:15.6pt,entry-spacing:15.6pt)
    }else if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let declarations()={
    let pairs=(("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("AI use declaration","ai-declaration"))
    {
      heading(numbering:none)[Declarations]
      for (label,k) in pairs{let key=if named{k}else{k+"-blind"};if k in ("conflicts","funding"){heading(numbering:none,label);s(key);parbreak()}else{section(label,key)}}
    }
  }
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note");section("Consent to participate","consent-participate");section("Consent to publish","consent-publication");section("Code availability","code-availability")};abstract();if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])};declarations();return}
  if mode=="cover"{title();identity();cover();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  title()
  identity()
  section("Title note",if named{"source-note"}else{"source-note-blind"})
  if named{section("Acknowledgements","acknowledgements");section("Author note","author-note");declarations();section("Consent to participate","consent-participate");section("Consent to publish","consent-publication");section("Code availability","code-availability");if mode=="complete"{cover()}else if ("cover-letter","previous-presentation","parent-study","special-issue","suggested-reviewers","excluded-reviewers").any(present){block[Cover letter and reviewer details are supplied separately.]}}
  abstract()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
    oni-run-in-headings(s("body"),levels:(4,5));s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  if not named{declarations()}
  section("Additional notes","notes")
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
