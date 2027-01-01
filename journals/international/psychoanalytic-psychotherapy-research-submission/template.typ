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
  let venue="Psychoanalytic Psychotherapy"
  set document(title:meta.title,author:people.map(a=>a.name))
  let short=meta.at("short_title",default:"")
  set page(paper:"a4",margin:1in,header:context{
    grid(columns:(1fr,auto),column-gutter:10pt,if has(short){upper(short)}else{[]},counter(page).display("1"))
  })
  set par.line(numbering:if mode in ("main","complete") and meta.at("line_numbers",default:false){"1"}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:12pt)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.8pt,spacing:15.8pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:13pt,weight:"regular")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"regular")
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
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
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,align(left,text(size:12pt,weight:"bold",meta.title)))}
  let identity()=if named{
    set align(left)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      if has(a.at("note",default:"")){block(width:100%,a.note)}
      block(width:100%,text(size:12pt,[#a.name#if has(a.at("degree",default:"")){[, #a.degree]}]));if details.len()>0{block(width:100%,text(style:"italic",details.join("; ")))}
    }
    let ca=people.find(a=>a.at("corresponding",default:false))
    if ca==none{ca=people.find(a=>has(a.at("email",default:"")))}
    if ca!=none{block([*Correspondence:* #ca.name, #ca.at("email",default:"")])}
    if has(meta.at("correspondence_address",default:"")){block([*Postal address:* #meta.correspondence_address])}
    if has(meta.at("correspondence_phone",default:"")){block([*Telephone:* #meta.correspondence_phone])}
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:11pt,leading:15.8pt,entry-spacing:15.8pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")

  }
  let key(k)=if named{k}else{k+"-blind"}
  let abs-parts=(("Introduction","abstract-objective"),("Method","abstract-methods"),("Results","abstract-results"),("Discussion","abstract-conclusion"))
  let has-abstract=present("abstract") or abs-parts.any(x=>present(x.at(1)))
  let abstract-block()=if has-abstract{
    heading(numbering:none)[Abstract]
    if present("abstract"){s("abstract");parbreak()}
    for (label,k) in abs-parts{if present(k){[#strong(label+":") #s(k)];parbreak()}}
  }
  let declarations()={
    if named{section("Acknowledgements","acknowledgements")};section("AI use statement",key("ai-declaration"));section("Disclosure statement",key("conflicts"));section("Funding",key("funding"));section("Author contributions",key("author-contributions"));if named{section("Notes on contributors","biography")}
    section("Data availability",key("data-availability"));section("Code availability",key("code-availability"));section("Consent for publication",key("consent-publication"))
  }
  let ethics(k,nested:false)={
    for (label,field) in (("Ethics approval",key("ethics")),("Consent to participate",key("consent")),("Trial registration",key("trial-registration")),("Trial registry URL",key("trial-registration-url"))){
      if present(field){heading(numbering:none,level:if nested{2}else{1},label);s(field);parbreak()}
    }
  }
  let manuscript-body()={
    set par(first-line-indent:0.2in,spacing:15.8pt)
    set heading(numbering:none)
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{ethics(key,nested:true)}
      x
    }
    if stop==none{ethics(key,nested:mi!=none)}
  }
  let appendix()=if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    set figure(numbering:n=>"A"+str(n));set math.equation(numbering:n=>"(A"+str(n)+")")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("appendix")
  }}
  let main-body()={manuscript-body();s("tables");s("figures")}
  show footnote.entry:e=>context{if not query(<joee-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let title-page()={title();identity();private-front()}
  if mode=="title"{title-page();return}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter")};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  if named{title-page();pagebreak(weak:true)}else{title()}
  if not named{section("Title note","source-note-blind")}
  abstract-block()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  if present("body") and has-abstract{pagebreak(weak:true)}
  main-body()
  declarations();section("Additional notes","notes")
  let confidentiality=meta.at(if named{"patient_anonymization"}else{"patient_anonymization_blind"},default:"")
  if present("body") or has(confidentiality){
    heading(numbering:none)[Patient anonymization statement]
    if has(confidentiality){confidentiality;parbreak()}
  }
  references()
  appendix()
  section("Figure captions","figure-legends");section("Table captions","table-legends")
  if mode=="complete"{if present("supplement"){section("Supplementary material","supplement")};if named{section("Cover letter","cover-letter")}}
  else{if named and present("cover-letter"){block([Cover letter is supplied separately.])};if present("supplement"){block([Supplementary material is supplied separately.])}}
}
