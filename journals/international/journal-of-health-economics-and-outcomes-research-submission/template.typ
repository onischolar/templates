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
  let research=meta.at("article_type",default:"research")!="letter"
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,left:25mm,right:25mm,bottom:20mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+3pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:.5pt,inset:4pt,align:left+top)
  show figure.caption:set par(spacing:5pt,leading:5pt)
  show table.cell:set par(spacing:4pt,leading:4pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:16pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.find(a=>a.at("corresponding",default:false))
    if corresponding==none{corresponding=people.find(a=>has(a.at("email",default:"")))}
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let vals=units+("degree","department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){vals.push("Present address: "+a.present_address)}
      block(width:100%,[#strong(if a==corresponding{[Corresponding Author’s Name:]}else{[Additional Author’s Name:]}) #a.name#if vals.len()>0{[; #vals.join("; ")]}])
    }
    for (k,l) in (("author_degrees",[Academic degrees]),("correspondence_address",[Corresponding Author’s Complete Contact Information]),("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){if has(meta.at(k,default:"")){block([#l: #meta.at(k)])}}
    section("Contact details","contact-details")
  }
  let title-content()={
    block([*Title of the Manuscript:* #meta.title]);identity()
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    for (k,l) in (("word_count",[Manuscript Word Count]),("table_count",[Number of Tables]),("figure_count",[Number of Figures]),("supplement_count",[Number of Supplemental Materials]),("reference_count",[Number of References])){if has(meta.at(k,default:"")){block([*#l:* #meta.at(k)])}}
    if named{section("Author Biography","author-biographies")}
  }
  let cover-content()=if named{
    title();identity();s("cover-letter")
    if has(meta.at("special_issue",default:"")){block([*Special issue:* #meta.special_issue])}
    section("Conflict of Interest","conflicts");section("Author Contributions (CRediT)","author-contributions");section("Funding","funding");section("Potential Reviewers","potential-reviewers")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let abstract()={
    let parts=(("Background",s("abstract-background")),("Objectives",s("abstract-objectives")),("Methods",s("abstract-methods")),("Results",s("abstract-results")),("Conclusions",s("abstract-conclusions")))
    if present("abstract") or parts.any(x=>has(x.last())){
      heading(numbering:none,[Abstract])
      if research{if present("abstract"){s("abstract");parbreak()};for (l,v) in parts{if has(v){[*#l:* #v];parbreak()}}}
      else{(s("abstract"),..parts.map(x=>x.last())).filter(has).join([ ])}
    }
    if not named and meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let body-table(body)=context{
    let start=here()
    counter("jheor-tab-note").update(0)
    {
      show footnote:f=>{
        counter("jheor-tab-note").step()
        context{let mark=str(counter("jheor-tab-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jheor-table-note>]}
      }
      body
    }
    context{let ns=query(selector(<jheor-table-note>).after(start).before(here()));for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])};if ns.len()>0{counter(footnote).update(n=>n - ns.len())}}
  }
  let nc=counter("jheor-endnote")
  show footnote.entry:e=>context{if not query(<jheor-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jheor-endnote>).any(m=>m.value.origin==e.note.location()) and not query(<jheor-source-note>).any(m=>m.value==e.note.location()){e}}
  let endnotes()=context{
    let notes=query(<jheor-endnote>).map(m=>m.value)
    if notes.len()>0 or present("notes"){
      heading(numbering:none)[Endnotes]
      for n in notes{block(width:100%,[#metadata(none)#label("jheor-endnote-"+str(n.index))#super(str(n.index)) #n.body])}
      s("notes")
    }
  }
  let collect(content,only:false)={
    let capture-one(f)=context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<jheor-art>])
      if not only{block([#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is submitted separately.]}])}
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jheor-art>#if not only{block([Table appears after the references.])}])
    if only{show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none;set heading(bookmarked:false,outlined:false);show image:none;show footnote:f=>context{pdf.artifact([#metadata(f.location())<jheor-source-note>])};content}else{content}
  }
  let art(kind,display:true,main:false)=context{
    let xs=query(<jheor-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if xs.len()>0{
      if main{pagebreak(weak:true)}
      heading(numbering:none,if kind==table{[Tables]}else if display{[Figures]}else{[Figure legends]})
      for (i,x) in xs.enumerate(){
        if display{
          if i>0{pagebreak(weak:true)}
          if kind==table{if x.n!=none or has(x.title){block(width:100%,sticky:true,[#strong[#"Table" #x.n] #x.title])};body-table(x.body)}
          else{if x.n!=none{block([Figure #x.n])};align(center,x.body)}
        }else{if x.n!=none or has(x.title){block(width:100%,[#strong[Figure #x.n] #x.title])}}
        if kind==table or not display{if has(x.translated){block(x.translated)};if has(x.note){block(x.note)};if has(x.footnotes){x.footnotes}}
      }
    }
    if kind==image and not display{section("Additional figure legends","figure-legends")}
  }
  if mode=="title"{set page(numbering:none,margin:1in);title-content();return}
  if mode=="cover"{cover-content();return}
  if mode=="graphical-abstract"{set page(width:12cm,height:auto,margin:0pt,numbering:none);show figure:f=>f.body;s("graphical-abstract");return}
  if mode=="supplement"{title();identity();section("Supplementary material","supplement");section("Supplementary captions","supplementary-caption");references();return}
  if mode in ("tables","figures","legends"){
    title();set footnote.entry(separator:none)
    collect({s("body");s("appendix");s("figures");s("tables")},only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends");return
  }
  if named and (people.len()>0 or present("contact-details") or has(meta.at("word_count",default:""))){
    {set page(numbering:none,margin:1in);title-content();pagebreak(weak:true)}
    counter(page).update(1)
  }
  title();abstract()
  let ai-key=safe("ai-declaration")
  let body-content()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)<=2 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)<=items.at(mi).at("depth",default:1))}
    let ai()=if present(ai-key){if mi==none{section("AI use in methods",ai-key)}else{heading(level:calc.min(3,items.at(mi).depth+1),numbering:none)[AI use];s(ai-key);parbreak()}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  }
  collect({
    show footnote:f=>context{nc.step();context{let n=nc.get().first();[#metadata((index:n,body:f.body,origin:f.location()))<jheor-endnote>#link(label("jheor-endnote-"+str(n)),super(str(n)))]}}
    body-content();s("figures");s("tables")
    if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  })
  endnotes()
  section("Ethics approval",safe("ethics"));section("Informed consent",safe("consent"));section("Trial registration",safe("trial-registration"));section("Animal care",safe("animal-care"))
  if (named and present("acknowledgements")) or present(ai-key){heading(numbering:none)[Acknowledgments];if named{s("acknowledgements");parbreak()};if present(ai-key){[AI use: #s(ai-key)];parbreak()}}
  section("Funding",safe("funding"));section("Data availability statement",safe("data-availability"));section("Reporting guidelines","reporting-guidelines")
  if not named{section("Conflict of Interest","conflicts-blind")}
  references()
  art(image,display:false,main:true)
  art(table,main:true)
  section("Table legends","table-legends")
  if mode=="complete"{art(image,display:true,main:true)}
  if present("graphical-abstract"){if mode=="complete"{section("Graphical abstract","graphical-abstract")}else{block([Graphical abstract is submitted separately.])}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is submitted separately.])}}
  section("Supplementary captions","supplementary-caption")
  if named and (present("cover-letter") or present("author-contributions") or present("conflicts") or present("potential-reviewers")){if mode=="complete"{pagebreak(weak:true);cover-content()}else{block([Cover letter and author disclosures are submitted separately.])}}
}
