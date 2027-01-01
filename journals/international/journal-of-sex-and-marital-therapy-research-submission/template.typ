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
  let venue="Journal of Sex & Marital Therapy"
  set document(title:meta.title,author:people.map(a=>a.name))
  let end-artwork=meta.at("end_artwork",default:false)
  let short=meta.at("short_title",default:"")
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    grid(columns:(1fr,auto),column-gutter:10pt,if has(short){upper(short)}else{[]},counter(page).display("1"))
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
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
  let title()=if has(meta.title){block(width:100%,below:9pt,align(center,text(size:12pt,weight:"bold",meta.title)))}
  let identity()=if named{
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
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")

  }
  let key(k)=if named{k}else{k+"-blind"}
  let abstract-block()=if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
  let declarations()={
    if (("ai-declaration","conflicts","funding","author-contributions","data-availability","code-availability","consent-publication")+(if named{("ethics","consent")}else{()})).any(k=>present(key(k))){
      heading(numbering:none)[Declarations]
      for (label,k) in (("AI use statement","ai-declaration"),("Conflict of interest","conflicts"),("Funding","funding"),("Author contributions","author-contributions"),("Availability of data and material","data-availability"),("Code availability","code-availability"),("Consent for publication","consent-publication"))+(if named{(("Ethics approval","ethics"),("Consent to participate","consent"))}else{()}){
        if present(key(k)){heading(numbering:none,level:2,label);s(key(k));parbreak()}
      }
    }
    if named{section("Notes on contributors","biography")}
  }
  let ethics(k,nested:false)={
    for (label,field) in (("Ethics approval",key("ethics")),("Consent to participate",key("consent")),("Trial registration",key("trial-registration")),("Trial registry URL",key("trial-registration-url"))){
      if present(field) and (not named or field not in ("ethics","consent")){heading(numbering:none,level:if nested{2}else{1},label);s(field);parbreak()}
    }
  }
  let manuscript-body()={
    set par(first-line-indent:0.5in,spacing:15.6pt)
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
    let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<gcan-art>])
        if not only{block(width:100%,[Insert #f.supplement #n here — appears after the references.])}
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<gcan-art>]);if not only{[Table appears after the references.];parbreak()}}
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<gcan-hidden-note>])}
      show heading:set heading(bookmarked:false,outlined:false)
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<joee-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let art(kind,legends:false,break-first:true)=context{
    let items=query(<gcan-art>).map(m=>m.value).filter(x=>kind==none or x.kind==kind)
    for (i,x) in items.enumerate(){
      if not legends and (break-first or i>0){pagebreak(weak:true)}
      let cap=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if (x.kind==table or (x.kind==image and not legends)) and cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
      if x.kind==table{body-table(x.body)}else if not legends{align(center,x.body)}
      if x.kind==image and legends and cap!=none{block(width:100%,above:6pt,cap)}
      if legends or x.kind==table or (x.kind==image and not legends){if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)};x.footnotes}
    }
  }

  let title-page()={title();identity();private-front();if named{section("Acknowledgements","acknowledgements");declarations()}}
  if mode=="title"{title-page();return}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter")};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  if named{title-page();pagebreak(weak:true)}
  title()
  if not named{section("Title note","source-note-blind")}
  abstract-block()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  if present("body") and present("abstract"){pagebreak(weak:true)}
  if end-artwork{capture(main-body())}else{main-body()}
  if not named{declarations()};section("Additional notes","notes");references()
  if end-artwork{art(none)}
  appendix()
  section("Figure captions","figure-legends");section("Table captions","table-legends")
  if mode=="complete"{if present("supplement"){section("Supplementary material","supplement")};if named{section("Cover letter","cover-letter")}}
  else{if named and present("cover-letter"){block([Cover letter is supplied separately.])};if present("supplement"){block([Supplementary material is supplied separately.])}}
}
