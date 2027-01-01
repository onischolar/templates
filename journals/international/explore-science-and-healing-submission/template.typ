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
  let research=meta.at("article_type",default:"research") in ("research","brief","review","case","hypothesis")
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+3pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:.5pt),inset:4pt,align:left+top)
  show figure.caption:set par(spacing:5pt,leading:5pt)
  show table.cell:set par(spacing:4pt,leading:4pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:16pt,weight:"bold",meta.title))}
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
    let orgs=people.map(units).flatten().dedup(key:u=>u.name)
    let corresponding=people.find(a=>a.at("corresponding",default:false))
    if corresponding==none{corresponding=people.find(a=>has(a.at("email",default:"")))}
    let marks(a)=units(a).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
    if people.len()>0{block(width:100%,below:8pt,people.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a==corresponding{super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", "))}
    if has(meta.at("group_name",default:"")){block([Collaborative author group: #meta.group_name])}
    for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u.name])}
    for a in people{let addr=a.at("address",default:"");if has(addr) and not units(a).any(u=>addr==u.name){block([#a.name: #addr])}}
    if corresponding!=none{block([*Corresponding author:* #corresponding.name#if has(corresponding.at("email",default:"")){[, #corresponding.email]}])}
    for (k,l) in (("author_degrees",[Academic degrees]),("correspondence_address",[Postal address]),("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){if has(meta.at(k,default:"")){block([#l: #meta.at(k)])}}
    section("Contact details","contact-details")
  }
  let title-content()={title();identity();if named{section("Acknowledgments","acknowledgements");section("Declaration of competing interests","conflicts")}}
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let abstract()={
    let parts=(("Objective",(s("abstract-background"),s("abstract-objectives")).filter(has).join([ ])),("Methods",s("abstract-methods")),("Interventions",s("abstract-interventions")),("Main outcome measures",s("abstract-outcomes")),("Results",s("abstract-results")),("Conclusions",s("abstract-conclusions")))
    if present("abstract") or parts.any(x=>has(x.last())){
      heading(numbering:none,[Abstract])
      if research{if present("abstract"){s("abstract");parbreak()};for (l,v) in parts{if has(v){[*#l:* #v];parbreak()}}}
      else{(s("abstract"),..parts.map(x=>x.last())).filter(has).join([ ])}
    }
    if meta.keywords_list.len()>0{block([*#"Key words":* #meta.keywords_list.join("; ")])}
  }
  let body-table(body)=context{
    let start=here()
    counter("explore-tab-note").update(0)
    {
      show footnote:f=>{
        counter("explore-tab-note").step()
        context{let mark=str(counter("explore-tab-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<explore-table-note>]}
      }
      body
    }
    context{let ns=query(selector(<explore-table-note>).after(start).before(here()));for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])};if ns.len()>0{counter(footnote).update(n=>n - ns.len())}}
  }
  show footnote.entry:e=>context{if not query(<explore-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<explore-source-note>).any(m=>m.value==e.note.location()){e}}
  let collect(content,only:false)={
    let capture-one(f)=context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<explore-art>])
      if not only{block([#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is submitted separately.]}])}
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<explore-art>#if not only{block([Table appears after the references.])}])
    if only{show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none;set heading(bookmarked:false,outlined:false);show image:none;show footnote:f=>context{pdf.artifact([#metadata(f.location())<explore-source-note>])};content}else{content}
  }
  let art(kind,display:true,main:false)=context{
    let xs=query(<explore-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if xs.len()>0{
      if main{pagebreak(weak:true)}
      heading(numbering:none,if kind==table{[Tables]}else if display{[Figures]}else{[Figure legends]})
      for (i,x) in xs.enumerate(){
        if display{
          if i>0{pagebreak(weak:true)}
          if kind==table{if x.n!=none or has(x.title){block(width:100%,sticky:true,[#strong[#"Table" #x.n] #x.title])};body-table(x.body)}
          else{if x.n!=none{block([#"Fig." #x.n])};align(center,x.body)}
        }else{if x.n!=none or has(x.title){block(width:100%,[#strong[#"Fig." #x.n] #x.title])}}
        if kind==table or not display{if has(x.translated){block(x.translated)};if has(x.note){block(x.note)};if has(x.footnotes){x.footnotes}}
      }
    }
    if kind==image and not display{section("Additional figure legends","figure-legends")}
  }
  if mode=="title"{set page(numbering:none);title-content();return}
  if mode=="cover"{title();identity();if named{s("cover-letter")};return}
  if mode=="disclosure"{title();identity();section("Declaration of competing interests",safe("conflicts"));return}
  if mode=="highlights"{section("Highlights","highlights");return}
  if mode=="supplement"{title();identity();section("Supplementary material","supplement");section("Supplementary captions","supplementary-caption");references();return}
  if mode in ("tables","figures","legends"){
    title();set footnote.entry(separator:none)
    collect({s("body");s("appendix");s("figures");s("tables")},only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends");return
  }
  if named and (people.len()>0 or present("acknowledgements") or present("conflicts")){
    {set page(numbering:none);title-content();pagebreak(weak:true)}
    counter(page).update(1)
  }
  title();abstract()
  if has(meta.at("word_count",default:"")){block([Word count: #meta.word_count])}
  collect({s("body");s("figures");s("tables")
    if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  })
  section("Ethics approval",safe("ethics"));section("Informed consent",safe("consent"));section("Trial registration",safe("trial-registration"));section("Animal care",safe("animal-care"))
  if not named{section("Declaration of competing interests","conflicts-blind")}
  section("Funding",safe("funding"))
  if named{section("CRediT authorship contribution statement","author-contributions");section("Collaborative group members","group-members")}
  section("Data availability statement",safe("data-availability"));section("Reporting guidelines","reporting-guidelines");section("Additional notes","notes")
  section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",safe("ai-declaration"))
  references()
  art(table,main:true)
  section("Table legends","table-legends")
  art(image,display:false,main:true)
  if mode=="complete"{art(image,display:true,main:true)}
  if present("highlights"){if mode=="complete"{section("Highlights","highlights")}else{block([Highlights are submitted separately.])}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is submitted separately.])}}
  section("Supplementary captions","supplementary-caption")
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block([Cover letter is submitted separately.])}}
}
