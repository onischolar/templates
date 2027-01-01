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
  let typ=meta.at("article_type",default:"research")
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("sciento-table-note").update(0)
    {
      show footnote:f=>{
        counter("sciento-table-note").step()
        context{let mark=numbering("a",counter("sciento-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<sciento-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<sciento-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<sciento-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:12pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{section("Acknowledgments","acknowledgements")}
    if present(key("writing-assistance")){block([Writing assistance: #s(key("writing-assistance"))])}
    heading(numbering:none)[Author Contributions]
    if named{s("author-contributions")}else{s("author-contributions-blind")};parbreak()
    heading(numbering:none)[Statements and Declarations]
    for (label,k,flag,v) in (("Ethical considerations","ethics","ethics_not_applicable",[Not applicable]),("Consent to participate","consent","consent_not_applicable",[Not applicable]),("Consent for publication","consent-publication","publication_not_applicable",[Not applicable]),("Declaration of conflicting interest","conflicts","conflict_not_applicable",[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]),("Funding statement","funding","funding_not_applicable",[No financial support was received for this research.]),("Data availability","data-availability","data_not_applicable",[Not applicable])){
      heading(level:2,numbering:none,label)
      if present(key(k)){s(key(k))}else if meta.at(flag,default:false){v}
      parbreak()
    }
    section("Materials availability",key("materials-availability"));section("Code availability",key("code-availability"))
  }
  let abstract()={
    let fields=(("Purpose","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    if present("abstract") or fields.any(p=>present(p.at(1))) or has(meta.at("trial_registration",default:"")){
      if typ=="editorial" and mode!="complete"{block([The abstract is not included in editorials.])}else{
        heading(numbering:none)[Abstract];s("abstract");parbreak()
        for (label,k) in fields{if typ=="protocol"{block([#strong(label): #s(k)])}else if present(k){s(k);parbreak()}}
        if has(meta.at("trial_registration",default:"")){block([Clinical trial registration: #meta.trial_registration])}
      }
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Author note","author-note")}
  }
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter");if present("writing-assistance"){block([Writing assistance: #s("writing-assistance")])}}
  if mode=="cover"{title-page();cover();return}
  if mode=="review-only"{title();heading(numbering:none)[Supplemental Material – For Review Only];set figure(numbering:"S1");s("review-only-supplement");return}
  if mode=="title"{title-page();abstract();return}
  if mode=="supplement"{title();block([Nucleic Acid Therapeutics]);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  title-page();abstract();section("List of symbols","symbols")
  counter(footnote).update(0)
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={for (label,k) in (("Ethics approval","ethics"),("Informed consent","consent"),("AI use declaration","ai-declaration")){let safe=key(k);if present(safe){heading(level:2,numbering:none,label);s(safe);parbreak()}}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{tail()};x}
    if stop==none{tail()}
  },levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
  }}
  section("Additional notes","notes")
  if present("body") or present("abstract"){declarations()}
  references()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");section("Supplementary material captions","supplementary-caption")
  if named and ("cover-letter","writing-assistance").any(present){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if present("review-only-supplement"){if mode=="complete"{section("Supplemental Material – For Review Only","review-only-supplement")}else{block([Review-only supplementary material accompanies the submission separately.])}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
