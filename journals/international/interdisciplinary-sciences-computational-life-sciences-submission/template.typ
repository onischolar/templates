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
  let lead=3.8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.1")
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
    counter("iscls-table-note").update(0)
    {
      show footnote:f=>{
        counter("iscls-table-note").step()
        context{let mark=numbering("a",counter("iscls-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<iscls-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<iscls-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<iscls-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){if mode in ("main","complete","title"){let labels=(research:"Research Article", review:"Review");block(width:100%,below:4pt,text(style:"italic",labels.at(typ,default:"Research")))};block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))}
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let aff=people.map(units).flatten().dedup()
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    let corr(a)=a in marked or (marked.len()==0 and a==fallback)
    let group(k)={let v=meta.at(k,default:"");if has(v){v.split(regex(",\\s*"))}else{()}}
    let eq1=group("equal_group_one");let eq2=group("equal_group_two");let dead=group("deceased_authors");let consortium=group("consortium_authors")
    let current=people.map(a=>a.at("present_address",default:"")).filter(has).dedup()
    let address-mark(a)=if has(a.at("present_address",default:"")){"#"+numbering("a",current.position(x=>x==a.present_address)+1)}else{""}
    if people.len()>0{block(width:100%,below:8pt,people.enumerate().map(((i,a))=>{
      let n=str(i+1)
      let marks=units(a).map(v=>str(aff.position(x=>x==v)+1))
      if n in eq2{marks.push("&")}else if n in eq1 or a.at("equal_contribution",default:false){marks.push("¶")}
      if corr(a){marks.push("*")};let addr=address-mark(a);if addr!=""{marks.push(addr)}
      if n in dead{marks.push("†")};if n in consortium{marks.push("^")}
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join([, ],last:[ and ]))}
    for (i,v) in aff.enumerate(){block([#super(str(i+1)) #v])}
    for a in people{let details=("department","location","address","phone","orcid").map(k=>a.at(k,default:"")).filter(has);if details.len()>0{block([#a.name: #details.join("; ")])};if has(a.at("email",default:"")){block([#if corr(a){[*Corresponding author:* ]}#a.name: #a.email])}}
    for (i,v) in current.enumerate(){block([#super("#"+numbering("a",i+1)) Current address: #v])}
    if people.enumerate().any(((i,a))=>str(i+1) not in eq2 and (str(i+1) in eq1 or a.at("equal_contribution",default:false))){block([¶ First set of equal contributors])}
    if people.enumerate().any(((i,a))=>str(i+1) in eq2){block([& Second set of equal contributors])}
    if people.enumerate().any(((i,a))=>str(i+1) in dead){block([† Deceased])}
    if people.enumerate().any(((i,a))=>str(i+1) in consortium){block([\^ Consortium/group authorship])}
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Human and animal research compliance","human-animal-compliance"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions")){
      if k in ("funding","conflicts"){heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
    }
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if parts.any(present){heading(numbering:none)[Abstract];parts.filter(present).map(s).join([ ]);parbreak()}
    if present("trial-registration"){block([*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
  }
  let cover-fields=("cover-letter","reviewer-suggestions","reviewer-exclusions","reuse-material")
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter");section("Suggested reviewers","reviewer-suggestions");section("Excluded reviewers","reviewer-exclusions");section("Re-use of material and unpublished works","reuse-material")}
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();if named{declarations()};abstract();return}
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption")}
  if mode=="supplement"{title();block([Interdisciplinary Sciences: Computational Life Sciences]);identity();supplement();references();return}
  if named and (people.len()>0 or present("acknowledgements") or present("funding") or present("conflicts") or present("author-contributions")){title-page();declarations();pagebreak(weak:true);title()}else{title-page()};abstract()
  counter(footnote).update(0)
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={
      for (label,k) in (("AI use declaration","ai-declaration"),){
        let field=if k in ("sequence-accession","protein-accession"){k}else{key(k)}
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
  if not named and ("funding-blind","conflicts-blind","data-availability-blind","ethics-blind","author-contributions-blind","consent-blind","materials-availability-blind","code-availability-blind","consent-publication-blind","human-animal-compliance-blind").any(present){declarations()}
  references()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and cover-fields.any(present){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","supplementary-caption").any(present){if mode=="complete"{supplement()}else{if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
