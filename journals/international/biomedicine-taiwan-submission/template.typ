#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ai-declaration","ethics","data-availability","competing-interests","funding","trial-registration","consent-participate","consent","consent-publication","ethics-methods"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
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
  let primary=a.find(x=>x.at("corresponding",default:false))
  if primary==none{primary=a.find(x=>has(x.at("email",default:"")))}
  let title()={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:12pt,meta.title))}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    for (i,x) in a.enumerate(){
      let degree=""
      block(width:100%,[#x.name#if has(degree){[, #degree]}#if has(marks(x)){super(marks(x))}#if x==primary{super("*")}#if x in equal{super("†")}])
      if has(x.at("present_address",default:"")){block(width:100%,[Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[† #equal.map(x=>x.name).join(", ") contributed equally.])}
    for x in a{
      if x==primary{
        block(width:100%,[#if x==primary{[Correspondence: ]}#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("phone",default:"")){[, #x.phone]}])
      }
    }
    if has(s("contact-details")){s("contact-details")}
  }
  let article=g("article_type",d:"research")
  let methods-labels=("methods","materials and methods","material and methods","patients and methods")
  let is-methods(n)=n.func()==heading and lower(n.body.at("text",default:"")) in methods-labels
  let nodes=s("body").at("children",default:(s("body"),))
  let has-methods=nodes.any(is-methods)
  let ai-disclosure()=if has(s("ai-declaration")){block(width:100%,[*Declaration of AI-assisted technologies:* #s("ai-declaration")])}
  let na=()
  let statement(label,ks,na-names:(),negative:false,negative-text:[Not applicable.])={
    let vals=ks.map(s).filter(has)
    if has(s("body")) or g("document_part")=="declarations" or vals.len()>0 or negative or na-names.any(x=>x in na){
      head(label)
      if vals.len()>0{vals.join(parbreak())}else if negative{negative-text}else if na-names.any(x=>x in na){[Not applicable.]}
    }
  }
  let method-ethics()=if has(s("ethics-methods")){s("ethics-methods")}else{s("ethics")}
  let declarations()={
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    statement([Funding],("funding",),negative:g("no_funding",d:false),negative-text:[The authors received no funding for this work.])
    statement([Conflict of Interest],("competing-interests",),negative:g("no_competing_interests",d:false),negative-text:[The authors declare no conflicts of interest.])
    if article not in ("letter","editorial") or has(s("author-contributions")) or has(s("credit")){if meta.is_blind{statement([Author Contributions],("author-contributions-blind","credit-blind"))}else{statement([Author Contributions],("author-contributions","credit"))}}
    if article in ("research","short") or has(s("data-availability")){statement([Data Availability],("data-availability",))}
    if has(s("ethics")) or has(s("ethics-methods")){head([Ethics Approval]);if has(s("ethics")){s("ethics")}else{s("ethics-methods")}}
    if has(s("consent")){sec("consent",[Consent to Participate])}
    if article=="case" or has(s("consent-publication")){statement([Consent for Publication],("consent-publication",))}
    if has(s("ai-declaration")){sec("ai-declaration",[AI Use Declaration])}
  }
  let title-page()={
    block(width:100%,strong(g("article_type",d:"research").replace("research","Original Article").replace("case","Case Report").replace("short","Short Communication").replace("review","Review Article").replace("letter","Letter to the Editor").replace("editorial","Editorial")))
    title();identities()
    if not meta.is_blind and has(g("correspondence_fax")){block(width:100%,[Fax: #g("correspondence_fax")])}
    if has(g("short_title")){block(width:100%,[*Running title:* #g("short_title")])}
    if has(g("word_count")){block(width:100%,[*Main text word count:* #g("word_count")])}
    if has(g("abstract_word_count")){block(width:100%,[*Abstract word count:* #g("abstract_word_count")])}
    if g("document_part",d:"main")=="title"{declarations();if has(s("ethics-methods")) and has(s("ethics")){sec("ethics-methods",[Methods ethics information])};sec("trial-registration",[Trial registration])}
  }
  let abs-labs=((("abstract-background",),[Background/Introduction]),(("abstract-purpose","abstract-objective","abstract-aim"),[Purpose/Aim]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions","abstract-discussion"),[Conclusion]))
  let has-abstract()=has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) or has(s("trial-registration"))
  let abstracts()={
    if has-abstract(){
      head([Abstract]);if has(s("abstract")){s("abstract")}
      for (ks,l) in abs-labs{let v=ks.map(s).filter(has);if v.len()>0{if article in ("case","short","letter","review","editorial"){v.join(parbreak())}else{block(width:100%)[#strong[#l:] #v.join(parbreak())]}}}
      if has(s("trial-registration")){block(width:100%,s("trial-registration"))}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.sorted(key:x=>lower(x)).join("; ")])}
  }
  let body-text()={
    let done=false
    for n in nodes{
      if n.func()==heading and n.at("depth",default:1)==1{pagebreak(weak:true)}
      n
      if not done and is-methods(n){
        if has(method-ethics()){block(width:100%,[*Ethics approval and consent:* #method-ethics()])}
        if has(s("consent")){s("consent")}
        done=true
      }
    }
    
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    head([References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{s("bib_manual")}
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
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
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
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Figure]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if i>0{pagebreak(weak:true)}
      if (kind==table or (not legends and kind==image)) and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and legends{block(width:100%,above:if legends{15.6pt}else{6pt},caption)}
      if (legends or kind==table) and x.translated!=none{block(above:if legends{15.6pt}else{6pt},x.translated)}
      if (legends or kind==table) and x.note!=none{block(above:if legends{15.6pt}else{6pt},x.note)}
      if not legends{x.footnotes}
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
  let supplement-index()={
    show selector(text).or(heading,figure,table,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    pdf.artifact(render-appendix())
  }
  let part=g("document_part",d:"main")
  if part=="supplement"{set par.line(numbering:none);title();render-appendix();s("supplementary");sec("supplement-legends",[Supplementary captions]);refs();return}
  if part in ("figures","tables","legends"){
    set par.line(numbering:none)
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({s("body");s("figures");s("tables")})
    if part=="legends"{block(width:100%,strong([Figure Legends]));s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="legends")
    return
  }
  if part=="title"{title-page();return}
  if part=="declarations"{title();identities();declarations();return}
  if part=="cover"{set page(numbering:none);title();if not meta.is_blind{identities();sec("cover-letter",[Cover letter])};return}
  let main-present=has-abstract() or meta.keywords_list.len()>0 or ("body","bibliography","bib_manual","figures","tables","appendix","supplementary","figure-legends").any(k=>has(s(k)))
  if meta.is_blind{title()}else{title-page()}
  if not main-present{return}
  if has-abstract() or meta.keywords_list.len()>0{if not meta.is_blind{pagebreak(weak:true)};abstracts()}
  {
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if f.kind==image and part=="complete"{block(width:100%,align(center,{p.body;block([Figure #n])}))}else{block(width:100%,[Insert #if f.kind==table{[Table]}else{[Figure]} #n here])}
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);block(width:100%)[Insert Table here]}
    body-text();s("figures");s("tables")
  }
  pagebreak(weak:true);declarations()
  pagebreak(weak:true);refs()
  if has(s("appendix")){pagebreak(weak:true);render-appendix()}
  context if has(s("figure-legends")) or query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);head([Figure legends]);s("figure-legends");separate-art(image,legends:true)}
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  if part=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);head([Supplementary Materials]);s("supplementary")}
    sec("supplement-legends",[Supplementary captions])
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter]);s("cover-letter")}
  }else if ("supplementary","supplement-legends").any(k=>has(s(k))){block(width:100%)[Supplementary materials are supplied separately.]}
}
