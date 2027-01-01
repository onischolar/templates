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
  let venue="BMJ Evidence-Based Medicine"
  let structured=true
  let article-label="Original research"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):it=>upper(it)
  show heading.where(level:3):set text(weight:"regular")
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
    let ca=people.find(a=>a.at("corresponding",default:false))
    if ca==none{ca=people.find(a=>has(a.at("email",default:"")))}
    if ca!=none{block([*Correspondence:* #ca.name, #ca.at("email",default:"")])}
    if has(meta.at("correspondence_address",default:"")){block([*Postal address:* #meta.correspondence_address])}
    if has(meta.at("correspondence_phone",default:"")){block([*Telephone:* #meta.correspondence_phone])}
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")

  }
  let key(k)=if named{k}else{k+"-blind"}
  let abs-parts=(("abstract-background","Objective"),("abstract-design-setting","Design and setting"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusions"))
  let abstract-block()={
    if present("abstract") or abs-parts.any(x=>present(x.at(0))){
      heading(numbering:none)[Abstract]
      s("abstract")
      for (k,label) in abs-parts{if present(k){if structured{parbreak();[*#label:* #s(k)]}else{[ #s(k)]}}}
      
    }
  }
  let declarations()={
    let pairs=(("Funding","funding"),("Competing Interests","conflicts"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Code availability","code-availability"),("Author Contributions","author-contributions"),("Acknowledgements","acknowledgements"),("Guarantor","guarantor"),("Provenance and peer review","provenance"))
    if present("body") or pairs.any(x=>present(key(x.at(1)))){
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in pairs{
        if k in ("funding","conflicts","data-availability") or present(key(k)){heading(numbering:none,level:2,label);if present(key(k)){s(key(k));parbreak()}}
      }
    }
  }
  let ai(k,nested:false)={
    let ppi=key("patient-public-involvement")
    if present(ppi){heading(numbering:none,level:if nested{2}else{1})[Patient and public involvement];s(ppi);parbreak()}
    if present(k){heading(numbering:none,level:if nested{2}else{1})[AI use declaration];s(k);parbreak()}
  }
  let manuscript-body()={
    set heading(numbering:none)
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{ai(key,nested:true)}
      x
    }
    if stop==none{ai(key,nested:mi!=none)}
  }
  let summary()={
    heading(numbering:none)[Key messages]
    for (k,l) in (("key-known","What is already known on this topic"),("key-adds","What this study adds"),("key-implications","How this study might affect research, practice or policy")){
      heading(numbering:none,level:2,l)
      if present(k){s(k);parbreak()}
    }
  }
  let title-meta()={
    if has(meta.at("short_title",default:"")){block([*Running head:* #meta.short_title])}
    if has(meta.at("word_count",default:"")){block([*Manuscript word count:* #meta.word_count])}
    if has(meta.at("abstract_word_count",default:"")){block([*Abstract word count:* #meta.abstract_word_count])}
  }
  let trial()=if present(key("trial-registration")) or present(key("trial-registration-url")){
    heading(numbering:none)[Trial registration]
    if present(key("trial-registration")){s(key("trial-registration"));parbreak()}
    if present(key("trial-registration-url")){s(key("trial-registration-url"));parbreak()}
  }
  let appendix()=if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    set figure(numbering:n=>"A"+str(n));set math.equation(numbering:n=>"(A"+str(n)+")")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("appendix")
  }}
  let table-groups(c)=if not has(c){()}else{c.at("children",default:(c,)).fold(([],),(arr,el)=>if el.func()==parbreak{arr+([],)}else if el.func() in (figure,table){arr+(el,[])}else{arr.slice(0,-1)+(arr.last()+el,)}).filter(c=>c!=[])}
  let table-refs(c)=if c.func()==ref{(c.target,)}else if c.has("children"){c.children.map(table-refs).flatten()}else if c.has("body"){table-refs(c.body)}else if c.has("child"){table-refs(c.child)}else{()}
  let place-tables(body)=context{
    let chunks=table-groups(s("tables"))
    let paras=table-groups(body)
    let located=query(<ebm-table-location>).map(m=>m.value)
    let first=chunks.enumerate().map(((i,c))=>paras.position(p=>located.any(m=>m.index==i and m.target in table-refs(p) and located.filter(v=>v.target==m.target).len()==1)))
    let put(i)={
      show figure.where(kind:table):f=>context{if f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<ebm-table-location>])};f}
      chunks.at(i);parbreak()
    }
    for (i,paragraph) in paras.enumerate(){paragraph;parbreak();for j in range(chunks.len()).filter(j=>first.at(j)==i){put(j)}}
    for j in range(chunks.len()).filter(j=>first.at(j)==none){put(j)}
  }
  let main-body()={place-tables(manuscript-body());s("figures")}
  let capture(content,only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<jcsm-art>])
        if not only{block(width:100%,[Insert #f.supplement #n here — supplied separately.])}
      }
    }
    if only{
      show figure.where(kind:table):none
      show table:none
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jcsm-hidden-note>])}
      show heading:set heading(bookmarked:false,outlined:false)
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<joee-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jcsm-hidden-note>).any(m=>m.value==e.note.location()){e}}
  let artwork(legends:false,initial-break:true)=context{
    let items=query(<jcsm-art>).map(m=>m.value)
    for (i,p) in items.enumerate(){
      if legends{
        if p.n!=none or p.title!=none{block(width:100%,above:6pt,[#strong([#p.supplement #p.n]) #if p.title!=none{p.title}])}
        if p.translated!=none{block(p.translated)};if p.note!=none{block(p.note)};p.footnotes
      }else{
        if initial-break or i>0{pagebreak(weak:true)}
        align(center,p.body)
      }
    }
  }
  if mode=="title"{title();block(article-label);title-meta();identity();private-front();if named{section("Acknowledgements","acknowledgements")};return}
  if mode=="declarations"{title();identity();declarations();return}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter")};return}
  if mode=="figures"{capture({main-body();appendix()},only:true);artwork(initial-break:false);return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  title();block(width:100%,article-label);title-meta();identity();private-front()
  if present("body") or present("abstract") or abs-parts.any(x=>present(x.first())){pagebreak(weak:true)}
  if not named{section("Title note","source-note-blind")}
  abstract-block()
  trial()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  summary()
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block([Cover letter is supplied separately.])}}
  capture(main-body())
  declarations();section("Additional notes","notes");references()
  capture(appendix())
  context{if query(<jcsm-art>).len()>0 or present("figure-legends"){heading(numbering:none)[Figure legends]}}
  artwork(legends:true);s("figure-legends");section("Table legends","table-legends")
  if mode=="complete"{artwork();if present("supplement"){section("Supplementary material","supplement")}}
  else if present("supplement"){block([Supplementary material is supplied separately.])}
}
