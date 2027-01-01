#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let part=g("document_part",d:"main")
  let s(k)=slots.at(if meta.is_blind and k in ("ai-declaration","ai-research","ethics","data-availability","competing-interests","funding","trial-registration","consent","consent-publication","ethics-methods"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right,header:if has(g("short_title")){align(right,text(size:12pt,g("short_title")))})
  set text(font:latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if part in ("main","complete","title") and g("line_numbers",d:true)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:7.15pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let contacts=a.filter(x=>x.at("corresponding",default:false))
  if contacts.len()==0{let candidate=a.find(x=>has(x.at("email",default:"")));if candidate!=none{contacts=(candidate,)}}
  let title()={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:12pt,meta.title))}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    let degrees=g("author_degrees").split(";")
    for (i,x) in a.enumerate(){
      block(width:100%,[#x.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if has(marks(x)){super(marks(x))}#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}#if x in contacts{super("*")}#if x in equal{super("†")}])
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[† #equal.map(x=>x.name).join(", ") contributed equally.])}
    for x in a{
      if x in contacts{
        block(width:100%,[#if x in contacts{[Correspondence: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("address",default:"")){[, #x.address]}])
      }
    }
  }
  let private-contacts()=if not meta.is_blind{
    if a.any(x=>(x not in contacts and has(x.at("address",default:""))) or has(x.at("phone",default:""))) or has(s("contact-details")){
      head([Additional author contact information])
      for x in a{
        if (x not in contacts and has(x.at("address",default:""))) or has(x.at("phone",default:"")){block(width:100%,[#x.name#if x not in contacts and has(x.at("address",default:"")){[, #x.address]}#if has(x.at("phone",default:"")){[, #x.phone]}])}
      }
      s("contact-details")
    }
  }
  let methods-labels=("methods","materials and methods","material and methods","patients and methods")
  let is-methods(n)=n.func()==heading and lower(number-text(n.body)) in methods-labels
  let nodes=s("body").at("children",default:(s("body"),))
  let na=()
  let statement(label,ks,na-names:(),negative:false,negative-text:[Not applicable.])={
    let vals=ks.map(s).filter(has).dedup()
    if has(s("body")) or g("document_part")=="declarations" or vals.len()>0 or negative or na-names.any(x=>x in na){
      head(label)
      if vals.len()>0{vals.join(parbreak())}else if negative{negative-text}else if na-names.any(x=>x in na){[Not applicable.]}
    }
  }
  let method-ethics()=if has(s("ethics-methods")){s("ethics-methods")}else{s("ethics")}
  let disclosures()={
    statement([Declaration of competing interests],("competing-interests",),negative:not meta.is_blind and g("no_competing_interests",d:false),negative-text:[The authors declare no conflicts of interest.])
  }
  let declarations()={
    if not meta.is_blind{sec("author-contributions",[Author contributions])}else{sec("author-contributions-blind",[Author contributions])}
    sec("data-availability",[Data availability]);sec("consent-publication",[Consent for publication]);sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
  }
  let conflict-doc()={title();identities();disclosures()}
  let method-statements()={
    if has(method-ethics()) or has(s("consent")){head([Ethics and consent]);method-ethics();if has(s("ethics-methods")) and has(s("ethics")){s("ethics")};s("consent")}
    if has(s("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);s("ai-research")}
  }
  let title-page()={
    title();identities()
    if has(g("short_title")){block(width:100%,[*Running title:* #g("short_title")])}
    if has(g("word_count")){block(width:100%,[*Main text word count:* #g("word_count")])}
    if has(g("abstract_word_count")){block(width:100%,[*Abstract word count:* #g("abstract_word_count")])}
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    statement([Funding],("funding",),negative:not meta.is_blind and g("no_funding",d:false),negative-text:[No funding was received.]);disclosures()
    sec("supplement-list",[Supplementary material])
    if not meta.is_blind{sec("study-group",[Collaborative author group])}
  }
  let abs-labs=((("abstract-background",),[Background]),(("abstract-objective",),[Objective]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions]))
  let has-abstract()=has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) or has(s("trial-registration"))
  let abstracts()={
    if has-abstract(){
      head([Abstract]);if has(s("abstract")){s("abstract")}
      for (ks,l) in abs-labs{let v=ks.map(s).filter(has);if v.len()>0{block(width:100%)[#strong[#l:] #v.join(parbreak())]}}
    }
    if has(s("trial-registration")){block(width:100%,s("trial-registration"))}
    if has(g("level_of_evidence")){block(width:100%,[*Level of Evidence:* #g("level_of_evidence")])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let body-text()={
    let in-methods=false
    let done=false
    let first-content=true
    let has-method-section=nodes.any(is-methods)
    let method-fields=has(method-ethics()) or has(s("consent")) or has(s("ai-research"))
    for n in nodes{
      if not has-method-section and not done and n.func()==heading and lower(number-text(n.body))=="results" and method-fields{pagebreak(weak:true);head([Materials and Methods]);method-statements();done=true}
      if in-methods and n.func()==heading and n.at("depth",default:1)==1 and not is-methods(n){method-statements();done=true;in-methods=false}
      if not first-content and n.func()==heading and n.at("depth",default:1)==1 and lower(number-text(n.body)) in ("introduction","materials and methods","methods","results","discussion","conclusion","conclusions"){pagebreak(weak:true)}
      n
      if n.func()==heading and n.at("depth",default:1)==1{first-content=false}
      if is-methods(n){in-methods=true}
    }
    if not done and method-fields{if not in-methods and not has-method-section{head([Materials and Methods])};method-statements()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);head([References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    content
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark+")")#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark+")") #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, only-art:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Figure]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if i>0 and not legends{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and not only-art{block(width:100%,above:if legends{15.6pt}else{6pt},caption)}
      if x.translated!=none and not only-art{block(above:if legends{15.6pt}else{6pt},x.translated)}
      if x.note!=none and not only-art{block(above:if legends{15.6pt}else{6pt},x.note)}
      if not legends and not only-art{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let supplement-content()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  if part=="supplement"{title();supplement-content();sec("supplement-legends",[Supplementary captions]);refs();return}
  if part in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({s("body");s("figures");s("tables");render-appendix()})
    if part=="legends"{block(width:100%,strong([Figure and Table Legends]));s("figure-legends");separate-art(table,legends:true)}
    separate-art(if part=="tables"{table}else{image},legends:part=="legends")
    return
  }
  if part=="title"{title-page();return}
  if part=="declarations"{conflict-doc();return}
  if part=="cover"{set page(numbering:none);title();if not meta.is_blind{identities();private-contacts();sec("cover-letter",[Cover letter])};return}
  let main-present=has-abstract() or meta.keywords_list.len()>0 or ("body","bibliography","bib_manual","figures","tables","appendix","supplementary","figure-legends").any(k=>has(s(k)))
  if meta.is_blind{title()}else{title-page()}
  if not main-present{return}
  if not meta.is_blind{pagebreak(weak:true);title()}
  if has-abstract() or meta.keywords_list.len()>0{abstracts();pagebreak(weak:true)}
  {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      if part=="main" and p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        block(width:100%,[#if f.kind==table{[Table]}else{[Figure]} #n is supplied as a separate file.])
      }else{f}
    }
    show table:t=>if part=="main"{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);block(width:100%)[Unnumbered table is supplied as a separate file.]}else{t}
    body-text();s("figures");s("tables")
    if has(s("appendix")){pagebreak(weak:true);render-appendix()}
  }
  if meta.is_blind{statement([Funding],("funding",),negative:not meta.is_blind and g("no_funding",d:false),negative-text:[No funding was received.]);disclosures()}
  declarations();refs()
  context if has(s("figure-legends")) or query(<export-art>).len()>0{pagebreak(weak:true);head([Figure and Table Legends]);s("figure-legends");separate-art(image,legends:true);separate-art(table,legends:true)}
  if part=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);head([Supplementary Materials]);supplement-content()}
    sec("supplement-legends",[Supplementary captions])
    if not meta.is_blind{private-contacts()}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter]);s("cover-letter")}
  }else if ("supplementary","supplement-legends").any(k=>has(s(k))){block(width:100%)[Supplementary materials are supplied separately.]}
}
