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
  let venue="Annals of Hepato-Biliary-Pancreatic Surgery"
  let lead=15.6pt
  let bib-lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+3pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("ahbps-table-note").update(0)
    {
      show footnote:f=>{
        counter("ahbps-table-note").step()
        context{let n=counter("ahbps-table-note").get().first();let mark=numbering("a",n);[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ahbps-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<ahbps-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<ahbps-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<ahbps-source-note>).any(m=>m.value==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){
    let kinds=(research:"Original article",technical:"How-I-Do-It technical report",case:"Case report")
    block(width:100%,below:5pt,text(size:12pt,kinds.at(meta.at("article_type",default:"research"),default:"Original Article")))
    block(width:100%,below:9pt,text(size:12pt,weight:"bold",meta.title))
  }
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
    let orgs=people.map(units).flatten().dedup(key:u=>u.name)
    let current=people.map(a=>a.at("present_address",default:"")).filter(x=>has(x) and not orgs.any(u=>u.name==x)).dedup()
    let corresponding=people.find(a=>a.at("corresponding",default:false))
    if corresponding==none{corresponding=people.find(a=>has(a.at("email",default:"")))}
    let marks(a)={
      let ms=units(a).map(u=>str(orgs.position(v=>v.name==u.name)+1))
      let addr=a.at("present_address",default:"")
      let ci=current.position(x=>x==addr)
      if ci!=none{ms.push(str(orgs.len()+ci+1))}
      ms.join(",")
    }
    if people.len()>0{block(width:100%,below:8pt,people.map(a=>[#a.name#if has(marks(a)){super(marks(a))}]).join(", "))}
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u.name])}
    for (i,addr) in current.enumerate(){block([#super(str(orgs.len()+i+1)) Present address: #addr])}
    for a in people{if has(a.at("note",default:"")){block([#a.name: #a.note])}}
    for a in people{let addr=a.at("address",default:"");if has(addr) and not units(a).any(u=>addr==u.name){block([#a.name: #addr])}}
    if corresponding!=none{block([*Corresponding author:* #corresponding.name#if has(corresponding.at("email",default:"")){[, #corresponding.email]}])}
    for (k,l) in (("correspondence_address",[Address]),("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){if has(meta.at(k,default:"")){block([#l: #meta.at(k)])}}
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    if mode in ("main","complete"){pagebreak(weak:true)}
    set par(leading:bib-lead,spacing:bib-lead)
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:bib-lead,entry-spacing:bib-lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let kind=meta.at("article_type",default:"research")
  let title-content()={
    title();identity()
    if has(meta.at("short_title",default:"")){block([*Running title:* #meta.short_title])}
    section("Funding sources",safe("funding"))
    section("Abbreviations","abbreviations")
  }
  let cover-content()=if named{
    title();identity();s("cover-letter")
    section("Author contributions","author-contributions");section("Author approval","author-approval");section("Prior publication and presentation","prior-presentation");section("Preprint","preprint");section("AI use declaration","ai-declaration")
  }
  let abstract()={
    let parts=(([Backgrounds/Aims],s("abstract-background")),([Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusions],s("abstract-conclusions")))
    let has-abs=present("abstract") or parts.any(x=>has(x.last()))
    if has-abs{
      heading(numbering:none)[Abstract]
      if kind=="research"{if present("abstract"){s("abstract");parbreak()};for (l,v) in parts{if has(v){[*#l:* #v];parbreak()}}}
      else{(s("abstract"),..parts.map(x=>x.last())).filter(has).join([ ])}
      if present(safe("trial-registration")){block([*Clinical trial registration:* #s(safe("trial-registration"))])}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let collect(content,only:false)={
    let capture-one(f)=context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<ahbps-art>])
      if not only{block([#f.supplement #if n!=none{n} appears after the reference list.])}
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ahbps-art>#if not only{block([Table appears in the manuscript's Tables section.])}])
    if only{show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none;set heading(bookmarked:false,outlined:false);show image:none;show footnote:f=>context{pdf.artifact([#metadata(f.location())<ahbps-source-note>])};content}else{content}
  }
  let art(kind,display:true,main:false)=context{
    let xs=query(<ahbps-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if xs.len()>0{
      if main{pagebreak(weak:true)}
      heading(numbering:none,if kind==table{[Tables]}else if display{[Figures]}else{[Figure legends]})
      for (i,x) in xs.enumerate(){
        if display{
          if i>0{pagebreak(weak:true)}
          if kind==table{if x.n!=none or has(x.title){block(width:100%,sticky:true,[#strong[Table #x.n] #x.title])};body-table(x.body)}
          else{if x.n!=none{block([Fig. #x.n])};align(center,x.body)}
        }else{if x.n!=none or has(x.title){block(width:100%,[#strong[Fig. #x.n] #x.title])}}
        if kind==table or not display{
          if has(x.translated){block(x.translated)}
          if has(x.note){block(x.note)}
          if has(x.footnotes){x.footnotes}
        }
      }
    }
    if kind==image and not display{section("Additional figure legends","figure-legends")}
  }
  if mode=="title"{title-content();return}
  if mode=="cover"{set page(numbering:none);cover-content();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends");references();return}
  if mode in ("tables","figures","legends"){
    title();set footnote.entry(separator:none)
    collect({s("body");s("appendix");s("figures");s("tables")},only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends");return
  }
  if has(meta.title) and (people.len()>0 or has(meta.at("short_title",default:"")) or present(safe("funding")) or present("abbreviations")){
    title-content();pagebreak(weak:true)
  }else{title()}
  abstract()
  if not (present("abstract") or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(present)) and present(safe("trial-registration")){section("Clinical trial registration",safe("trial-registration"))}
  let body-content()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)<=2 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)<=items.at(mi).at("depth",default:1))}
    let ai()={
      for (l,k) in (("Statistical methods","statistical-methods"),("Ethics approval","ethics"),("Informed consent","consent"),("Animal care","animal-care")){
        let sk=if k=="statistical-methods"{k}else{safe(k)}
        if present(sk){if mi==none{section(l,sk)}else{heading(level:calc.min(3,items.at(mi).depth+1),numbering:none,l);s(sk);parbreak()}}
      }
    }
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:(4,5))
  collect({
    body-content()
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));oni-run-in-headings(s("appendix"),levels:(4,5))}}
  })
  section("Additional notes","notes")
  if (named and present("acknowledgements")) or present(safe("ai-declaration")){
    heading(numbering:none)[Acknowledgements]
    if named{s("acknowledgements");parbreak()}
    if present(safe("ai-declaration")){[AI use: #s(safe("ai-declaration"))];parbreak()}
  }
  section("Conflict of interest statement",safe("conflicts"))
  if named{section("Author’s Contributions","author-contributions")}
  section("Data availability statement",safe("data-availability"));section("Reporting guidelines","reporting-guidelines");section("Reporting checklist","reporting-checklist")
  references()
  art(table,main:true)
  section("Table legends","table-legends")
  art(image,display:false,main:true)
  art(image,display:true,main:true)
  section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends")
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is submitted separately.])}}
  if named and (present("cover-letter") or present("preprint") or present("prior-presentation") or present("author-approval") or present("ai-declaration")){if mode=="complete"{pagebreak(weak:true);cover-content()}else{block([Cover letter is submitted separately.])}}
}
