#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:2em))
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("acknowledgements","ai-declaration","ethics","data-availability","competing-interests","funding","trial-registration","consent-participate","consent","consent-publication","ethics-methods","preprint-disclosure","data-sharing-plan","patient-involvement","study-registration"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  let article=g("article_type",d:"research")
  let book=article=="book-review"
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:if book{1.8pt}else{15.6pt},spacing:if book{1.8pt}else{15.6pt},first-line-indent:0pt,justify:book)
  set heading(numbering:if g("heading_numbers",d:true){(..n)=>numbering(("I.","A.","1.","a.").at(calc.min(n.pos().len()-1,3)),n.pos().last())}else{none})
  show heading:set align(center)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:7.15pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt,top-edge:.85em,bottom-edge:-.15em)
  show footnote.entry:set par(leading:if book{1.8pt}else{15.6pt},spacing:if book{1.8pt}else{15.6pt},first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let primary=a.find(x=>x.at("corresponding",default:false))
  if primary==none{primary=a.find(x=>has(x.at("email",default:"")))}
  let title()={set par(first-line-indent:0pt);block(width:100%,align(center,text(weight:"bold",size:12pt,meta.title)))}
  let identities()=if a.len()>0{
    block(width:100%,a.map(x=>x.name).join([, ]))
    for u in orgs{block(width:100%,u.name)}
    if primary!=none{block(width:100%,[Corresponding author: #if has(g("correspondence_name")){g("correspondence_name")}else{primary.name}#if has(g("correspondence_address")){[, #g("correspondence_address")]}else if has(primary.at("address",default:"")){[, #primary.address]}#if has(primary.at("email",default:"")){[, #primary.email]}])}
    for x in a{if has(x.at("orcid",default:"")){block([#x.name — ORCID: #x.orcid])};if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])};if has(x.at("note",default:"")){block(x.note)}}
  }
  let private-contacts()=if not meta.is_blind{
    if a.any(x=>has(x.at("address",default:"")) or has(x.at("phone",default:""))) or has(s("contact-details")){
      head([Additional author contact information])
      for x in a{
        if has(x.at("address",default:"")) or has(x.at("phone",default:"")){block(width:100%,[#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("phone",default:"")){[, #x.phone]}])}
      }
      
      s("contact-details")
    }
  }
  let methods-labels=("methods","materials and methods","material and methods","patients and methods")
  let is-methods(n)=n.func()==heading and lower(n.body.at("text",default:"")) in methods-labels
  let nodes=s("body").at("children",default:(s("body"),))
  let title-page()={
    title();block(width:100%,strong((research:[Original article],commentary:[Commentary],book-review:[Book review]).at(article,default:[Original article])))
    if book and has(g("book_details")){block(width:100%,g("book_details"))}
    identities();if has(g("word_count")){block(width:100%,[*Word count (including footnotes):* #g("word_count")])}
    sec("ethics",[Ethical approval]);sec("competing-interests",[Conflict of interest]);if g("no_competing_interests",d:false) and not has(s("competing-interests")){[The authors declare no conflicts of interest.]}
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}else{sec("acknowledgements-blind",[Acknowledgements])}
    sec("funding",[Funding]);if g("no_funding",d:false) and not has(s("funding")){[No funding was received.]}
    if not meta.is_blind{sec("author-contributions",[Author contributions]);sec("credit",[CRediT])}
    else{sec("author-contributions-blind",[Author contributions]);sec("credit-blind",[CRediT])}
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-aim","abstract-purpose","abstract-methods","abstract-results","abstract-discussion","abstract-conclusion","abstract-conclusions")
  let has-abstract()=abs-keys.any(k=>has(s(k)))
  let abstracts()={
    if has-abstract(){head([Abstract]);abs-keys.map(s).filter(has).join(parbreak())}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.sorted().join("; ")])}
  }
  let method-statements()={sec("ethics-methods",[Ethical considerations]);sec("consent",[Informed consent]);sec("ai-declaration",[AI use disclosure])}
  let body-text()={
    let in-methods=false
    let done=false
    for n in nodes{
      if in-methods and n.func()==heading and n.at("depth",default:1)==1 and not is-methods(n){method-statements();done=true;in-methods=false}
      n
      if is-methods(n){in-methods=true}
    }
    if not done{method-statements()}
  }
  let refs()=if has(s("bib_manual")){head([Author-supplied references]);s("bib_manual")}
  let alt-text(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alt-text).flatten()+alt-text(c.at("body",default:none))}
  let alt-line(c)=block(width:100%,[Alt text: #alt-text(c).filter(has).dedup().join("; ")])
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
      if kind!=table and caption!=none and not only-art{block(width:100%,above:if legends{15.6pt}else{6pt},caption);alt-line(x.body)}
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
  let part=g("document_part",d:"main")
  if part=="supplement"{title();s("supplementary");sec("supplement-legends",[Supplementary captions]);if not meta.is_blind{sec("permissions",[Permissions])};refs();return}
  if part in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({s("body");s("figures");s("tables");render-appendix()})
    if part=="legends"{block(width:100%,strong([Figure Legends]));s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="legends")
    return
  }
  if part=="title"{title-page();return}
  if part=="cover"{set page(numbering:none);title();if not meta.is_blind{identities();private-contacts();sec("cover-letter",[Cover letter]);sec("ai-declaration",[AI use disclosure])};return}
  let main-present=has-abstract() or meta.keywords_list.len()>0 or ("body","bibliography","bib_manual","figures","tables","appendix","supplementary","figure-legends").any(k=>has(s(k)))
  if not meta.is_blind or article!="research"{title-page()}else{title()}
  if not main-present{return}
  if article=="research" and not meta.is_blind{pagebreak(weak:true);title()}
  if has-abstract() or meta.keywords_list.len()>0{abstracts()}

  {
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        block(width:100%,[Insert #if f.kind==table{[Table]}else{[Figure]} #n here])
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);block(width:100%)[Insert Table here]}
    body-text();s("figures");s("tables");if has(s("appendix")){pagebreak(weak:true);render-appendix()}
  }
  sec("data-availability",[Data availability]);sec("consent-publication",[Consent for publication]);refs()
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  context if has(s("figure-legends")) or query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);head([Figure legends]);s("figure-legends");separate-art(image,legends:true)}
  if part=="complete"{context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image,only-art:true)}}
  if part=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);head([Supplementary Materials]);s("supplementary")}
    sec("supplement-legends",[Supplementary captions])
    if not meta.is_blind{private-contacts();sec("permissions",[Permissions])}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter]);s("cover-letter");sec("ai-declaration",[AI use disclosure])}
  }else if ("supplementary","supplement-legends").any(k=>has(s(k))){block(width:100%)[Supplementary materials are supplied separately.]}
}
