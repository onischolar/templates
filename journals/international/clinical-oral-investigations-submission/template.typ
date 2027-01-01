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
  let target=meta.at("target_journal",default:"coi")
  let coi=target=="coi"
  let wju=target=="wju"
  let esj=target=="esj"
  let nrp=target=="nrp"
  let ijlm=target=="ijlm"
  let ijcars=target=="ijcars"
  let lasers=target=="lasers"
  let ear=target=="eaorl"
  let ecap=target=="ecap"
  let dys=target=="dys"
  let sppe=target=="sppe"
  let ejn=target=="ejn"
  let jei=target=="jei"
  let ncr=target=="ncr"
  let venue=if wju{"World Journal of Urology"}else if esj{"European Spine Journal"}else if nrp{"Neurological Research and Practice"}else if ijlm{"International Journal of Legal Medicine"}else if ijcars{"International Journal of Computer Assisted Radiology and Surgery"}else if lasers{"Lasers in Medical Science"}else if ear{"European Archives of Oto-Rhino-Laryngology"}else if ecap{"European Child & Adolescent Psychiatry"}else if dys{"Dysphagia"}else if sppe{"Social Psychiatry and Psychiatric Epidemiology"}else if ejn{"European Journal of Nutrition"}else if jei{"Journal of Endocrinological Investigation"}else if ncr{"Neurochemical Research"}else{"Clinical Oral Investigations"}
  let lead=3.8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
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
  let title()=if has(meta.title){
    let kinds=if ncr{(research:"Original Article",review:"Overview",ncr-original:"Original Article",ncr-overview:"Overview",ncr-comment:"Comment")}else if ejn{(research:"Original Article",review:"Review",brief:"Short Communication",correspondence:"Letter to the Editor",ejn-original:"Original Article",ejn-review:"Review",ejn-short:"Short Communication",ejn-letter:"Letter to the Editor",ejn-comment:"Comment")}else if jei{(research:"Original Article",review:"Review",brief:"Rapid Communication",correspondence:"Letter to the Editor",jei-original:"Original Article",jei-rapid:"Rapid Communication",jei-full-review:"Full Review",jei-short-review:"Short Review",jei-systematic:"Systematic Review / Meta-analysis",jei-opinion:"Opinion or Comment",jei-letter:"Letter to the Editor",jei-therapy:"Therapy in Practice",jei-position:"Position Statement",jei-consensus:"Consensus Statement",jei-guidelines:"Guidelines",jei-art:"Endo&Art")}else if sppe{(research:"Research",review:"Review",brief:"Brief Report",correspondence:"Correspondence",protocol:"Study Protocol",sppe-research:"Research",sppe-review:"Review",sppe-protocol:"Study Protocol",sppe-brief:"Brief Report",sppe-editorial:"Editorial",sppe-letter:"Correspondence",sppe-comment:"Comment")}else if dys{(research:"Research",case:"Clinical Conundrum",correspondence:"Matters Arising",dys-research:"Research",dys-case:"Clinical Conundrum",dys-comment:"Comment",dys-arising:"Matters Arising")}else if ecap{(research:"Research",review:"Review",correspondence:"Correspondence",ecap-research:"Research",ecap-review:"Review",ecap-meta:"Systematic Review / Meta-analysis",ecap-letter:"Correspondence")}else if ear{(research:"Original Article",review:"Review Article",brief:"Short Communication",correspondence:"Letter to the Editor",case:"Case report",ear-original:"Original Article",ear-review:"Review Article",ear-short:"Short Communication",ear-comment:"Comment",ear-letter:"Letter to the Editor",ear-case:"Case report",ear-how:"How I do It")}else if ijcars{(research:"Original Article",ijcars-original:"Original Article",review:"Review Article",brief:"Short Communication",ijcars-short:"Short Communication",ici:"Innovative Clinical Investigations",correspondence:"Letter to the Editor",debate:"Letter to the Editor")}else if lasers{(research:"Original Article",laser-original:"Original Article",review:"Review Article",laser-review:"Review Article",brief:"Brief Report",laser-brief:"Brief Report",correspondence:"Letter to the Editor",laser-letter:"Letter to the Editor",case:"Case Report")}else if ijlm{(research:"Research Article",review:"Review Article",brief:"Brief Report",correspondence:"Correspondence",case:"Case Report",genetics-brief:"Brief Report",genetics-research:"Research Article")}else if nrp{(research:"Research Article",nrp-original:"Research Article",review:"Review Article",nrp-review:"Review Article",arising:"Matters Arising",guideline:"Guidelines",position:"Position Statement",protocol:"Study Protocol")}else if wju{(research:"Research",review:"Review",brief:"Brief Report",correspondence:"Correspondence",debate:"Correspondence",case:"Case report")}else if esj{(research:"Original Article",review:"Review Article",brief:"Brief Report",correspondence:"Correspondence",debate:"Debate",case:"Case Report")}else{(research:"Research Article",review:"Review Article",brief:"Brief Report",correspondence:"Correspondence",debate:"Debate")}
    block(width:100%,below:5pt,text(size:10pt,kinds.at(meta.at("article_type",default:"research"),default:"Research Article")))
    block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))
  }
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
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let typ=meta.at("article_type",default:"research")
  let title-info()={
    title();identity()
    if sppe and (has(meta.at("sppe_word_count",default:"")) or present("body") or present("abstract")){block([Word count: #meta.at("sppe_word_count",default:"")])}
    if (ijcars or (ecap and typ not in ("correspondence","ecap-letter"))) and (has(meta.at("word_count",default:"")) or present("body") or present("abstract")){block([Word count: #meta.at("word_count",default:"")])}
    if named{
      for (label,k) in (("Corresponding telephone","correspondence_phone"),("Corresponding fax","correspondence_fax")){if has(meta.at(k,default:"")){block([#strong(label): #meta.at(k)])}}
      if present("source-note"){footnote(numbering:n=>"")[#s("source-note")]}
      section("Acknowledgments","acknowledgements");if esj or ear or dys{section("Funding","funding");section("Disclosures","conflicts")};section("Author note","author-note")
    }else{if present("source-note-blind"){footnote(numbering:n=>"")[#s("source-note-blind")]}}
    if coi and has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
  }
  let abstract()=if ((ecap and typ in ("correspondence","ecap-letter")) or (sppe and typ=="sppe-comment")) and mode!="complete"{
    if present("abstract") or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(present) or meta.keywords_list.len()>0{block(if sppe{[Abstract and keywords are not included in comments.]}else{[Abstract and keywords are not included in correspondence.]})}
  }else{
    let pairs=if ear and typ=="ear-how"{(("Background","abstract-objective"),("Method","abstract-methods"),("Conclusion","abstract-conclusions"))}else if coi{(("Objectives","abstract-objective"),("Materials and Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"),("Clinical Relevance","clinical-relevance"))}else{(("Purpose","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions"))}
    if present("abstract") or present("clinical-relevance") or pairs.any(((_,k))=>present(k)) or (jei and (typ=="jei-systematic" or has(meta.at("jei_registration",default:"")))) or ((ejn or jei) and has(meta.at("trial_registration",default:""))){
      heading(numbering:none)[Abstract];s("abstract")
      if ear and typ=="ear-how"{for (label,k) in pairs{block([#strong(label): #s(k)#if k=="abstract-methods" and present("abstract-results"){[ #s("abstract-results")] }])};if present("clinical-relevance"){s("clinical-relevance")}}else if nrp or ijlm or ecap or dys or ncr or (ejn and typ in ("brief","correspondence","ejn-short","ejn-letter","ejn-comment")) or (jei and typ=="jei-art"){for k in (("abstract-objective","abstract-methods","abstract-results","abstract-conclusions")+(if ecap{()}else{("clinical-relevance",)})){if present(k){s(k);parbreak()}}}else{for (label,k) in pairs{block([#strong(label): #s(k)#if not coi and k=="abstract-conclusions" and present("clinical-relevance"){[ #s("clinical-relevance")] }])}}
      if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
      if jei and (typ=="jei-systematic" or has(meta.at("jei_registration",default:""))){block([PROSPERO registration: #meta.at("jei_registration",default:"")])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let declarations()={
    let pairs=(("Funding","funding"),(if dys{"Research involving Human Participants and/or Animals"}else{"Ethics approval"},"ethics"),(if dys{"Informed consent"}else{"Consent to participate"},"consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),(if wju{"Authors’ Contribution"}else{"Author contributions"},"author-contributions"),(if dys{"Disclosure of potential conflicts of interest"}else{"Competing interests"},"conflicts"))
    if typ=="research" or not coi or pairs.any(((_,k))=>present(if named{k}else{k+"-blind"})){
      heading(numbering:none,if dys{[Compliance with Ethical Standards]}else if nrp or ijlm or ijcars or lasers or ear or ecap or sppe or ejn or jei or ncr{[Statements and Declarations]}else{[Declarations]})
      for (label,k) in pairs{let key=if named{k}else{k+"-blind"};if present(key) or (typ in ("research","nrp-original","laser-original","ecap-research","dys-research","sppe-research","sppe-brief","ejn-original","ejn-short","ncr-original") and not ijcars and not ear and not jei and k=="data-availability") or ((sppe or ejn) and typ=="brief" and k=="data-availability") or (not coi and k=="conflicts") or (ncr and k=="funding") or (ejn and k=="ethics" and meta.at("ejn_no_clinical_data",default:false)) or (wju and k=="author-contributions") or (ijlm and typ in ("genetics-brief","genetics-research") and k in ("data-availability","ethics","consent")){heading(level:2,numbering:none,label);if present(key){s(key)}else if ejn and k=="ethics" and meta.at("ejn_no_clinical_data",default:false){[The manuscript does not contain clinical studies or patient data.]}else if ejn and k=="conflicts" and meta.at("ejn_no_conflict",default:false){[The authors declare that they have no conflict of interest.]};parbreak()}}
    }
  }
  let junior-note=meta.at("junior_scientist_note",default:"")
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter");if ijlm and has(junior-note){parbreak();block(junior-note)}}
  if mode=="cover"{title();identity();cover();return}
  if mode=="title"{title-info();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  if (ear or dys) and mode!="complete"{title();identity();if named and (present("acknowledgements") or present("author-note") or present("source-note")){block([Author notes and acknowledgments accompany the separate title page.])}}else{title-info()}
  if esj and named and (present("body") or present("abstract")) and people.len()>0{pagebreak(weak:true);title()}
  if present("body") or present("abstract") or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions","clinical-relevance").any(present){abstract()}
  if dys and has(meta.at("dys_title",default:"")){heading(numbering:none)[Clinical question];block(meta.dys_title)}
  counter(footnote).update(0)
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let sub(t,k)=if present(k){heading(level:2,numbering:none,t);s(k);parbreak()}
    let methods-tail()={
      if ecap and has(meta.at("ecap_registration",default:"")){heading(level:2,numbering:none)[Review registration];block(meta.ecap_registration)}
      sub("Statistical methods","statistical-methods");sub("Clinical significance","clinical-significance");sub("Reporting guideline","reporting-guideline");sub("Population description","population-description");sub("Sampling period","sampling-period");sub("Quality assurance and data validation","quality-assurance")
      if coi{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}else{sub("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
    }
    for (i,x) in items.enumerate(){if stop!=none and i==stop{methods-tail()};x;if mi!=none and i==mi{sub("Hypothesis","research-hypothesis")}}
    if stop==none{if mi==none{sub("Hypothesis","research-hypothesis")};methods-tail()}
  },levels:(4,5))
  if ecap{if present("clinical-relevance"){heading(numbering:none)[Clinical relevance and implications];s("clinical-relevance");parbreak()}else if typ=="ecap-meta"{heading(numbering:none)[Clinical relevance and implications]}}
  if ncr and typ in ("review","ncr-overview"){
    let body=s("body")
    let pieces=if has(body){body.at("children",default:(body,))}else{()}
    let heads=pieces.filter(x=>x.func()==heading)
    let existing=heads.any(x=>lower(number-text(x.body))=="future directions")
    let last-is-future=heads.len()>0 and lower(number-text(heads.last().body))=="future directions"
    if not existing or present("future-directions"){if not last-is-future{heading(numbering:none)[Future Directions]};s("future-directions");parbreak()}
  }else{section("Future Directions","future-directions")}
  section("Patient Perspective","patient-perspective")
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    oni-run-in-headings(s("appendix"),levels:(4,5))
  }}
  if ear and (typ=="ear-how" or has(meta.at("ear_how_summary",default:""))){heading(numbering:none)[Ten key points];block(meta.at("ear_how_summary",default:""))}
  section("Additional notes","notes")
  if ncr{references()}
  if present("body") or present("abstract"){declarations()}
  if not ncr{references()}
  section("Additional figure legends","figure-legends");section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption")
  if present("supplement"){if mode=="complete"{section("Supplementary information","supplement")}else{block([Supplementary information is supplied separately.])}}
  if named and (present("cover-letter") or (ijlm and has(junior-note))){if mode=="complete"{pagebreak(weak:true);cover()}else{block([The cover letter accompanies the submission separately.])}}
}
