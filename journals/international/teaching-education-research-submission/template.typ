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
  let venue="Teaching Education"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(left)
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
  let title()=if has(meta.title){block(width:100%,below:9pt,[*Title:* #meta.title])}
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
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")

  }
  let key(k)=if named{k}else{k+"-blind"}
  let abstract-block()=section("Abstract","abstract")
  let title-declarations()=if named{
    section("Funding","funding");section("Disclosure statement","conflicts");section("Author contributions","author-contributions");section("Author biographies","biography")
  }
  let declarations()={
    if named{section("Acknowledgements","acknowledgements")}
    if not named{section("Funding","funding-blind");section("Disclosure statement","conflicts-blind");section("Author contributions","author-contributions-blind")}
    section("Data availability",key("data-availability"));section("Code availability",key("code-availability"));section("Consent for publication",key("consent-publication"))
  }
  let ethics(k,nested:false)={
    for (label,field) in (("Ethics approval",key("ethics")),("Consent to participate",key("consent")),("Trial registration",key("trial-registration")),("Trial registry URL",key("trial-registration-url")),("AI use declaration",k)){
      if present(field){heading(numbering:none,level:if nested{2}else{1},label);s(field);parbreak()}
    }
  }
  let manuscript-body()={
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
  show footnote.entry:e=>context{if not query(<joee-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let title-page()={title();identity();private-front();title-declarations()}
  if mode=="title"{title-page();return}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter")};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  if named{title-page();pagebreak(weak:true)}
  title()
  if not named{section("Title note","source-note-blind")}
  abstract-block()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords*]);block(width:100%,meta.keywords_list.join(", "))}
  main-body()
  declarations();section("Additional notes","notes");references();appendix()
  section("Figure captions","figure-legends");section("Table captions","table-legends")
  if mode=="complete"{if present("supplement"){section("Supplementary material","supplement")};if named{section("Cover letter","cover-letter")}}
  else{if named and present("cover-letter"){block([Cover letter is supplied separately.])};if present("supplement"){block([Supplementary material is supplied separately.])}}
}
