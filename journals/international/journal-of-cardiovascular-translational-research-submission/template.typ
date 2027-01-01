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
  let venue="Journal of Cardiovascular Translational Research"
  let structured=false
  let article-label=(original:"Original Article",review:"Review",methods:"Methods Article").at(meta.at("article_type",default:"original"))
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("joee-table-note").update(0)
    {
      show footnote:f=>{
        counter("joee-table-note").step()
        context{let mark=numbering("a",counter("joee-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<joee-table-note>]}
      }
      body
    }
    context{for m in query(selector(<joee-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show footnote.entry:e=>context{if not query(<joee-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      if has(a.at("note",default:"")){block(width:100%,a.note)}
      block(width:100%,[#strong(a.name)#if has(a.at("degree",default:"")){[, #a.degree]}#if details.len()>0{[: #details.join("; ")]}])
    }
    let lead=people.first(default:none)
    if lead!=none{block([*Lead author:* #lead.name])}
    let ca=people.find(a=>a.at("corresponding",default:false))
    if ca==none{ca=people.find(a=>has(a.at("email",default:"")))}
    if ca!=none{block([*Corresponding author:* #ca.name #ca.at("email",default:"") #meta.at("correspondence_phone",default:ca.at("phone",default:""))])}
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3.8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")

  }
  let key(k)=if named{k}else{k+"-blind"}
  let abs-parts=(("abstract-background","Purpose"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusions"))
  let abstract-block()={
    if present("abstract") or abs-parts.any(x=>present(x.at(0))){
      heading(numbering:none)[Abstract]
      s("abstract")
      for (k,label) in abs-parts{if present(k){if structured{parbreak();[*#label:* #s(k)]}else{[ #s(k)]}}}
      if present(key("trial-registration")){parbreak();s(key("trial-registration"))}
    }
  }
  let declarations()={
    if named{section("Acknowledgments","acknowledgements")}
    let pairs=(("Disclosures","conflicts"),("Human subjects and informed consent","ethics"),("Animal Studies","animal-studies"),("Sources of Funding","funding"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Code availability","code-availability"),("Author Contributions","author-contributions"))
    if present("body") or pairs.any(x=>present(key(x.at(1)))){
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in pairs{
        if k in ("funding","conflicts","ethics","animal-studies","data-availability") or present(key(k)){heading(numbering:none,level:2,label);if present(key(k)){s(key(k));parbreak()}}
      }
    }
  }
  let ai(k,nested:false)=if present(k){heading(numbering:none,level:if nested{2}else{1})[AI use declaration];s(k);parbreak()}
  let manuscript-body()={
    set heading(numbering:none)
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let cr=items.position(x=>x.func()==heading and x.body in ([Clinical Relevance],[Clinical relevance],[CLINICAL RELEVANCE]))
    let di=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Discussion],[DISCUSSION]))
    let ce=if cr!=none{range(cr+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)<=items.at(cr).at("depth",default:1))}else if di!=none{range(di+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let clinical()={if cr==none{heading(numbering:none)[Clinical Relevance]};if present("clinical-relevance"){s("clinical-relevance");parbreak()}}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{ai(key,nested:true)}
      if ce!=none and i==ce{clinical()}
      x
    }
    if stop==none{ai(key,nested:mi!=none)}
    if ce==none{clinical()}
  }
  let title-meta()={
    if has(meta.at("short_title",default:"")){block([*Short title:* #meta.short_title])}
    if has(meta.at("word_count",default:"")){block([*Total word count:* #meta.word_count])}
  }
  let visual()=if present("graphical-abstract") or present("graphical-abstract-legend"){heading(numbering:none)[Online Abstract Figure];{set figure(numbering:none);s("graphical-abstract")};s("graphical-abstract-legend")}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter")};return}
  if mode=="visual"{title();visual();return}
  if mode=="title"{
    title();block(width:100%,article-label);title-meta();identity();private-front();return
  }
  if mode=="declarations"{
    title();identity();declarations();return
  }
  if mode=="supplement"{
    title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return
  }
  title()
  block(width:100%,article-label)
  title-meta()
  identity()
  private-front()
  if not named{section("Title note","source-note-blind")}
  section("Abbreviations","abbreviations")
  abstract-block()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  if present("graphical-abstract") or present("graphical-abstract-legend"){if mode=="complete"{visual()}else{block([Online Abstract Figure and its legend are supplied separately.])}}
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block([Cover letter is supplied separately.])}}
  manuscript-body()
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  section("Additional notes","notes")
  declarations()
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
