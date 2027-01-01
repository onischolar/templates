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
  let target=meta.at("target_journal",default:"pcr")
  let tag=target=="tag"
  let pgr=target=="pgr"
  let myco=target=="mycorrhiza"
  let cellu=target=="cellulose"
  let hazards=target=="hazards"
  let pcr=not(tag or pgr or myco or cellu or hazards)
  let venue=if tag{"Theoretical and Applied Genetics"}else if pgr{"Plant Growth Regulation"}else if myco{"Mycorrhiza"}else if cellu{"Cellulose"}else if hazards{"Natural Hazards"}else{"Plant Cell Reports"}
  let fsize=if pgr{12pt}else{10pt}
  let lead=if pgr{4.56pt}else{3.8pt}
  set par.line(numbering:if (pgr or myco or cellu or hazards) and meta.at("line_numbers",default:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:fsize,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:fsize,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:fsize)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:fsize,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:fsize)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("pcr-table-note").update(0)
    {
      show footnote:f=>{
        counter("pcr-table-note").step()
        context{let mark=numbering("a",counter("pcr-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<pcr-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<pcr-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<pcr-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){if mode in ("main","complete","title"){let labels=(research:if myco{"Original Paper"}else{"Research"}, review:"Review", research-note:"Research Note", opinion:"Opinion", brief:"Brief Report", perspective:"Perspective", comment:"Comment", short-note:"Short Note", newscorner:"Newscorner");block(width:100%,below:4pt,text(style:"italic",labels.at(typ,default:"Research")))};block(width:100%,below:9pt,text(size:fsize,weight:"bold",meta.title))}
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
    if present("bibliography"){render-bib(slots.bibliography,size:fsize,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none,if myco{[Declarations]}else{[Statements and Declarations]})
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"))+(if pgr or myco or cellu or hazards{(("Author contributions","author-contributions"),)}else{()}){
      if k in ("conflicts","funding") or (k=="data-availability" and (tag or (not hazards and typ in ("research","research-note","brief","short-note")))){heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
    }
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ((pcr and typ in ("research","research-note")) or (tag and typ=="research")) or present("key-message"){heading(numbering:none)[Key Message];s("key-message");parbreak()}
    if parts.any(present){if pcr and typ=="research-note" and mode!="complete"{if mode=="main"{block([An abstract is not part of a Research Note; it remains in the complete manuscript.])}}else{heading(numbering:none)[Abstract];parts.filter(present).map(s).join([ ]);parbreak()}}
    if present("trial-registration"){block(width:100%,[*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{
      if pcr or tag{heading(numbering:none)[Author contributions];s("author-contributions");parbreak()}
      section("Acknowledgments","acknowledgements");section("Author note","author-note")
    }else{if pcr or tag{section("Author contributions","author-contributions-blind")}}
  }
  let cover-fields=("cover-letter","tag-review-novelty","tag-review-expertise","tag-policy-explanation","tag-data-restrictions","mycorrhiza-significance")
  let cover()=if named{
    heading(numbering:none)[Cover letter];s("cover-letter")
    for (label,k) in (("Novel contribution of review","tag-review-novelty"),("Author expertise and relevant publications","tag-review-expertise"),("Explanation of experimental policy deviations","tag-policy-explanation"),("Data sharing restrictions","tag-data-restrictions"),("Novelty and significance of Short Note","mycorrhiza-significance")){section(label,k)}
  }
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();abstract();return}
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");if not pcr{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)};s("supplement");section("Supplementary material captions","supplementary-caption")}
  if mode=="supplement"{title();block(if pcr{[Plant Cell Reports]}else{venue});identity();supplement();references();return}
  title-page();abstract()
  counter(footnote).update(0)
  oni-run-in-headings({
    set heading(numbering:if hazards{"1.1"}else{none})
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={
      for (label,k) in (("Quantitative RT-PCR details","qpcr-details"),("Nucleotide accession numbers","nucleotide-accession"),("Voucher specimen details","voucher-details"),("AI use declaration","ai-declaration")){
        let field=if k=="ai-declaration"{key(k)}else{k}
        if present(field){heading(level:2,numbering:none,label);s(field);parbreak()}
      }
    }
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
  if myco and (present("body") or present("abstract")){declarations()}
  references()
  if not myco and (present("body") or present("abstract")){declarations()}
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and cover-fields.any(present){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","supplementary-caption").any(present){if mode=="complete"{supplement()}else{if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
