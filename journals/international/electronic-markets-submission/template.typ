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
  let venue="Electronic Markets"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:if mode=="title"{(top:20mm,bottom:30mm,left:25mm,right:20mm)}else{25mm},header-ascent:29pt,footer-descent:10pt,header:context {
    if query(<em-cover>).any(x=>x.location().page()==here().page()){
      none
    }else{pdf.artifact(align(right,text(font:latin-sans,size:8pt,[page #counter(page).display()/#counter(page).final().first()])) )}
  },footer:context{
    if query(<em-cover>).any(x=>x.location().page()==here().page()){
      set par(leading:1.2pt,spacing:0pt)
      pdf.artifact(grid(columns:(31%,43%,26%),align:top, image("springer-logo.png",width:14.3mm),text(font:latin-sans,size:8pt,[Editorial Office:\ c/o Information Systems Institute\ Leipzig University\ www.electronicmarkets.org]),text(font:latin-sans,size:8pt,[\ Grimmaische Str. 12\ 04109 Leipzig, Germany\ editors\@electronicmarkets.org])))
    }
  })
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:13.1pt,spacing:19.1pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:19pt,below:19pt,sticky:true)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:13pt,spacing:13pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure.caption(separator:[: ])
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:1.55pt,spacing:3pt)
  show figure.caption:set par(leading:1.55pt,spacing:3pt)
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("phil-table-note").update(0)
    {
      show footnote:f=>{
        counter("phil-table-note").step()
        context{let mark=numbering("a",counter("phil-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<phil-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<phil-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<phil-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number): #strong(p.title)]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })

  let m(k)=meta.at(k,default:"")
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let field(label,value)=if has(value){grid(columns:(40%,60%),column-gutter:3pt,align:top,text(label),value);v(9pt)}
  let cover-heading(title-page:false)={
    [#metadata(none)<em-cover>]
    pdf.artifact(place(top+center,dy:if mode=="title"{-23pt}else{-37pt},image("banner.png",width:163.1mm)))
    v(if title-page{47pt}else{31pt})
    set par(leading:if title-page{2.1pt}else{5.8pt},spacing:6pt)
    align(center,text(font:("Arial",)+latin-sans,size:if title-page{14pt}else{18pt},weight:"bold",[Electronic Markets – The International Journal\ on Networked Business]))
    v(if title-page{24pt}else{8pt})
    align(center,text(font:("Arial",)+latin-sans,size:12pt,weight:"bold",if title-page{[Manuscript Title Page]}else{[Manuscript Template]}))
    v(20pt)
  }
  let form-section(label,k)=if present(k){block(above:8pt,below:3pt,text(font:latin-serif,size:10pt,weight:"bold",label));s(k);parbreak()}
  let identity()=if named{
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      field("Name of Author",strong(a.name))
      if details.len()>0{field("Affiliation and contact",details.join("; "))}
    }
    let ca=people.find(a=>a.at("corresponding",default:false))
    if ca==none{ca=people.find(a=>has(a.at("email",default:"")))}
    if ca!=none{field("Corresponding Author",(ca.name,ca.at("phone",default:""),ca.at("email",default:""),m("contact_fax")).filter(has).join("; "))}
    let consent=m("publish_email")
    if consent in ("yes","no"){field("Publish the email address with the article’s abstract",if consent=="yes"{"Yes"}else{"No"})}
    field("Date of Submission",m("submission_date"))
    field("Related links",m("related_links"))
    form-section("Contact details","contact-details")
    form-section("Brief Biography","author-bio")
    form-section("Title note","source-note")
    form-section("Acknowledgements","acknowledgements")
    form-section("Author note","author-note")
  }
  let declarations()={
    let items=(("Funding","funding"),("Competing Interests","conflicts"),("Author Contributions","author-contributions"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent to publish","consent-publication"),("Data availability","data-availability"))
    let chosen=items.map(((label,k))=>(label,if named{k}else{k+"-blind"})).filter(p=>present(p.at(1)) or (named and p.at(0) in ("Funding","Competing Interests")))
    if chosen.len()>0{
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in chosen{heading(level:2,numbering:none,label);s(k);parbreak()}
    }
  }
  let title-sheet()={
    cover-heading(title-page:true)
    {
      set text(font:("Arial",)+latin-sans,size:10pt)
      set par(leading:1.55pt,spacing:6pt)
      field("Article Title",meta.title)
      field("Subtitle",m("subtitle"))
      identity()
    }
    declarations()
  }
  let references()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:1.55pt,entry-spacing:11.55pt)}else{s("bib_manual")}
  }
  if mode=="title"{title-sheet();return}
  if mode=="supplement"{
    field("Article Title",meta.title)
    if named{identity()}
    heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return
  }
  if mode=="complete" and named{title-sheet();pagebreak(weak:true)}
  cover-heading()
  {
    set text(font:("Arial",)+latin-sans,size:10pt)
    set par(leading:1.55pt,spacing:6pt)
    field("Full title of article",meta.title)
    field("Subtitle",m("subtitle"))
    if meta.keywords_list.len()>0{field("Keywords",meta.keywords_list.join("; "))}
    field("JEL classification",m("jel_codes"))
    field("Word count",m("word_count"))
    field("Word processing program name and version number",m("processing_software"))
    if mode=="main" and named{identity()}
  }
  if present("abstract"){block(above:12pt,below:6pt,text(size:11pt,weight:"bold",[Abstract]));s("abstract")}
  pagebreak(weak:true)
  if not named{section("Title note","source-note-blind")}
  {
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
      x
    }
    if stop==none{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  }
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  section("Additional notes","notes")
  if mode!="complete" or not named{declarations()}
  references()
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
