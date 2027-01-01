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
  let venue="Psychonomic Bulletin & Review"
  let short=meta.at("short_title",default:"")
  let article=meta.at("article_type",default:"brief")
  let article-label=(brief:"Brief Report",theory:"Theoretical or Review Article",stage1:"Registered Report: Stage 1",stage2:"Registered Report: Stage 2",commentary:"Commentary").at(article)
  set document(title:meta.title,author:people.map(a=>a.name))
  let running=if has(short){upper(short)}else if has(meta.title){upper(meta.title.split(" ").fold("",(a,w)=>if a.len()+w.len()+1<=50{if a==""{w}else{a+" "+w}}else{a}))}else{""}
  set page(paper:"us-letter",margin:1in,header:context{set text(size:12pt);grid(columns:(1fr,auto),running,str(counter(page).get().first()))})
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:9pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt)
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
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(left,{set par(first-line-indent:0pt);strong(p.number);linebreak();emph(p.title)}));if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,align(center,text(size:12pt,weight:"bold",meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      if has(a.at("note",default:"")){block(width:100%,a.note)}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")
      section("Acknowledgements","acknowledgements")
  }
  let abstract-block()={
    set par(first-line-indent:0pt)
    section("Abstract","abstract")
    if present(if named{"trial-registration"}else{"trial-registration-blind"}){block(width:100%,s(if named{"trial-registration"}else{"trial-registration-blind"}))}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let declaration-pairs=(("Funding","funding"),("Conflicts of interest / Competing interests","conflicts"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Availability of data and materials","data-availability"),("Code availability","code-availability"))
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Declarations]
    for (label,k) in declaration-pairs{
      heading(numbering:none,level:2,label)
      if present(key(k)){s(key(k))}
      else if named and meta.at("not_applicable_declarations",default:false){[Not applicable]}
      parbreak()
    }
    if present(key("author-contributions")){heading(numbering:none,level:2)[Authors' contributions];s(key("author-contributions"));parbreak()}
  }
  let open-practices()={
    heading(numbering:none)[Open Practices Statement]
    if present(key("open-practices")){s(key("open-practices"))}
    parbreak()
  }
  let ai(k,nested:false)=if present(k){heading(numbering:none,level:if nested{2}else{1})[AI use declaration];s(k);parbreak()}
  let manuscript-body()={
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
  if mode=="title"{
    title();block(width:100%,article-label);if has(short){block(width:100%,[*Short title:* #short])};identity();private-front();if named{section("Funding","funding");section("Competing interests","conflicts");section("Author contributions","author-contributions")};return
  }
  if mode=="declarations"{title();identity();declarations();return}
  if mode=="supplement"{
    title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return
  }
  title()
  if has(short){block(width:100%,[*Short title:* #short])}
  identity()
  private-front()
  if not named{section("Title note","source-note-blind")}
  abstract-block()
  manuscript-body()
  s("figures");s("tables")
  section("Additional notes","notes")
  declarations()
  open-practices()
  references()
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
