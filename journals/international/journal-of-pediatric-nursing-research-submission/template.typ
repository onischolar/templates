#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s0(k)=slots.at(if meta.is_blind and k in ("acknowledgements","ai-declaration","ai-disclosure","conflict-of-interest","ethics","data-availability","competing-interests","funding","trial-registration","consent-participate","consent","consent-publication","ethics-methods","preprint-disclosure","data-sharing-plan","patient-involvement","study-registration"){k+"-blind"}else{k},default:[])
  let s(k)={
    let v=s0(k)
    let legacy=(ethics:"anonymous_ethics",consent:"anonymous_consent","consent-publication":"anonymous_consent_publication","data-availability":"anonymous_data_availability")
    if meta.is_blind and not has(v) and k in legacy{let x=g(legacy.at(k));if has(x){text(x)}else{v}}else{v}
  }
  let mode=g("document_mode",d:"manuscript")
  let part=(manuscript:"main",revision:"main","title-page":"title",artwork:"artwork").at(mode,default:mode)
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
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
  let units(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u+ (name:u.name_en)}else{u}).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let primary=a.find(x=>x.at("corresponding",default:false))
  if primary==none{primary=a.find(x=>has(x.at("email",default:"")))}
  let title()={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:12pt,meta.title))}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    let degrees=g("author_degrees").split(";");let roles=g("author_titles").split(";")
    for (i,x) in a.enumerate(){
      block(width:100%,[#x.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if has(roles.at(i,default:"")){[, #roles.at(i)]}#if has(marks(x)){super(marks(x))}#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}#if x==primary{super("*")}#if x in equal{super("†")}])
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
    if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[† #equal.map(x=>x.name).join(", ") contributed equally.])}
    for x in a{
      if x==primary{
        block(width:100%,[#if x==primary{[Correspondence: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("address",default:"")){[, #x.address]}])
      }
    }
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
  let article=g("article_type",d:"research")
  let methods-labels=("methods","materials and methods","material and methods","patients and methods")
  let is-methods(n)=n.func()==heading and lower(n.body.at("text",default:"")) in methods-labels
  let nodes=s("body").at("children",default:(s("body"),))
  let na=()
  let statement(label,ks,na-names:(),negative:false,negative-text:[Not applicable.])={
    let vals=ks.map(s).filter(has)
    if has(s("body")) or part=="declarations" or vals.len()>0 or negative or na-names.any(x=>x in na){
      head(label)
      if vals.len()>0{vals.join(parbreak())}else if negative{negative-text}else if na-names.any(x=>x in na){[Not applicable.]}
    }
  }
  let method-ethics()=if has(s("ethics-methods")){s("ethics-methods")}else{s("ethics")}
  let disclosures()={
    statement([Declaration of competing interests],("competing-interests","conflict-of-interest"),negative:g("no_competing_interests",d:false),negative-text:[The authors declare no conflicts of interest.])
  }
  let declarations()={
    if not meta.is_blind{statement([Author contributions],("author-contributions","credit"))}else{statement([Author contributions],("author-contributions-blind","credit-blind"))}
    sec("data-availability",[Data availability]);sec("consent-publication",[Consent for publication]);statement([Declaration of generative AI and AI-assisted technologies],("ai-declaration","ai-disclosure"))
  }
  let conflict-doc()={title();identities();disclosures()}
  let method-statements()={
    if has(method-ethics()) or has(s("consent")){head([Ethics and consent]);method-ethics();if has(s("ethics-methods")) and has(s("ethics")){s("ethics")};s("consent")}
  }
  let title-page()={
    title();identities()
    if has(g("running_title")){block(width:100%,[*Running title:* #g("running_title")])}
    if has(g("word_count")){block(width:100%,[*Main text word count:* #g("word_count")])}
    if has(g("abstract_word_count")){block(width:100%,[*Abstract word count:* #g("abstract_word_count")])}
    if has(g("figure_table_count")){block(width:100%,[*Figures and tables:* #g("figure_table_count")])}
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}else{sec("acknowledgements-blind",[Acknowledgments])}
    statement([Funding],("funding",),negative:g("no_funding",d:false),negative-text:[No funding was received.]);disclosures()
    sec("supplement-list",[Supplementary material])
    if not meta.is_blind{sec("study-group",[Collaborative author group])}
  }
  let abs-labs=((("abstract-background","abstract-purpose","abstract-objective","abstract-aim"),[Purpose]),(("abstract-methods",),[Design and methods]),(("abstract-case",),[Case description]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions","abstract-discussion"),[Conclusions]),(("abstract-implications",),[Implications for clinical practice]))
  let has-abstract()=has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) or has(s("trial-registration")) or (not meta.is_blind and has(g("trial_registration")))
  let abstracts()={
    if has-abstract(){
      head([Abstract]);if has(s("abstract")){s("abstract")}
      for (ks,l) in abs-labs{let v=ks.map(s).filter(has);if v.len()>0{if false{v.join(parbreak())}else{block(width:100%)[#strong[#l:] #v.join(parbreak())]}}}
    }
    if has(s("trial-registration")){block(width:100%,s("trial-registration"))}
    if not meta.is_blind and has(g("trial_registration")){block(width:100%,[Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let body-text()={
    let in-methods=false
    let done=false
    sec("introduction",[Introduction]);sec("methods",[Methods])
    if has(s("methods")){method-statements();done=true}
    for n in nodes{
      if in-methods and n.func()==heading and n.at("depth",default:1)==1 and not is-methods(n){method-statements();done=true;in-methods=false}
      n
      if is-methods(n){in-methods=true}
    }
    if not done{method-statements()}
    sec("results",[Results]);sec("discussion",[Discussion]);sec("conclusions",[Conclusion])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    head([References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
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
  if part=="highlights"{head([Highlights]);s("highlights");return}
  if part=="graphical-abstract"{set page(height:auto,width:13cm,margin:0pt,numbering:none);show figure:f=>f.body;s("graphical-abstract");return}
  if part=="supplement"{title();render-appendix();s("supplementary");sec("supplement-legends",[Supplementary captions]);sec("supplementary-references",[Supplementary references]);refs();return}
  if part in ("figures","tables","legends","artwork"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({body-text();s("figures");s("tables");render-appendix()})
    if part=="legends"{block(width:100%,strong([Figure Legends]));s("figure-legends")}
    if part=="artwork"{separate-art(image);separate-art(table);sec("figure-legends",[Figure legends])}else{separate-art(if part=="tables"{table}else{image},legends:part=="legends")}
    return
  }
  if part=="title"{title-page();return}
  if part=="declarations"{conflict-doc();return}
  if part=="cover"{set page(numbering:none);title();if not meta.is_blind{identities();private-contacts();sec("cover-letter",[Cover letter])};return}
  let main-present=has-abstract() or meta.keywords_list.len()>0 or ("body","introduction","methods","results","discussion","conclusions","bibliography","bib_manual","figures","tables","appendix","supplementary","figure-legends").any(k=>has(s(k)))
  if meta.is_blind{title()}else{title-page()}
  if not main-present{return}
  if not meta.is_blind{pagebreak(weak:true);title()}
  if has-abstract() or meta.keywords_list.len()>0{abstracts()}
  {
    show figure.where(kind:image): f=>context{
      let p=oni-parts(f)
      if part=="main" and p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((kind:image,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        block(width:100%,[Figure #n is supplied as a separate artwork file.])
      }else{f}
    }
    body-text();s("figures");s("tables")
  }
  if meta.is_blind{statement([Funding],("funding",),negative:g("no_funding",d:false),negative-text:[No funding was received.]);disclosures()}
  declarations();refs()
  if has(s("appendix")){pagebreak(weak:true);render-appendix()}
  context if has(s("figure-legends")) or query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);head([Figure captions]);s("figure-legends");separate-art(image,legends:true)}
  if part=="complete"{
    sec("highlights",[Highlights]);sec("graphical-abstract",[Graphical abstract])
    if has(s("supplementary")){pagebreak(weak:true);head([Supplementary Materials]);s("supplementary")}
    sec("supplement-legends",[Supplementary captions]);sec("supplementary-references",[Supplementary references])
    if not meta.is_blind{private-contacts()}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter]);s("cover-letter")}
  }else if ("supplementary","supplement-legends","supplementary-references").any(k=>has(s(k))){block(width:100%)[Supplementary materials are supplied separately.]}
}
