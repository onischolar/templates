#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ai-declaration","ethics","data-availability","competing-interests","funding","ethics-statement","trial-registration"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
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
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let title()={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:12pt,meta.title))}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    for (i,x) in a.enumerate(){
      let degree=""
      block(width:100%,[#x.name#if has(degree){[, #degree]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in equal{super("†")}])
      if has(x.at("present_address",default:"")){block(width:100%,[Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[† #equal.map(x=>x.name).join(", ") contributed equally.])}
    for x in a{
      if x.at("corresponding",default:false) or (not a.any(y=>y.at("corresponding",default:false)) and x==a.find(y=>has(y.at("email",default:"")))){
        block(width:100%,[#if x.at("corresponding",default:false){[Correspondence: ]}#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("phone",default:"")){[, #x.phone]}])
      }
    }
    if has(s("contact-details")){s("contact-details")}
    
  }
  let article=g("article_type",d:"research")
  let methods-labels=("methods","materials and methods","material and methods","patients and methods")
  let is-methods(n)=n.func()==heading and lower(n.body.at("text",default:"")) in methods-labels
  let nodes=s("body").at("children",default:(s("body"),))
  let has-methods=nodes.any(is-methods)
  let ai-disclosure()={
    if has(s("body")) or has(s("ai-declaration")) or g("no_ai",d:false){
      block(width:100%,[*Declaration of AI-assisted technologies:* #if has(s("ai-declaration")){s("ai-declaration")}else if g("no_ai",d:false){[No AI-assisted technologies were used.] }])
    }
  }
  let article-info()={
    if has(s("ethics-statement")){sec("ethics-statement",[Ethical statements])}
    if has(s("body")) or has(s("competing-interests")){head([Conflict of interest]);if has(s("competing-interests")){s("competing-interests")}else if g("no_competing_interests",d:false){[No potential conflicts of interest were reported.]}}
    if has(s("body")) or has(s("funding")){head([Funding]);if has(s("funding")){s("funding")}else if g("no_funding",d:false){[No funding to declare.]}}
    if not meta.is_blind{
      if has(s("body")) or has(s("author-contributions")) or has(s("credit")){head([Author contributions]);s("author-contributions");s("credit")}
      sec("acknowledgements",[Acknowledgments])
    }
    sec("data-availability",[Data availability])
    if not has-methods and (has(s("ai-declaration")) or g("no_ai",d:false)){if not has(s("acknowledgements")){head([Acknowledgments])};ai-disclosure()}
  }
  let title-page()={
    title();identities()
    block(width:100%,[*Manuscript type:* #if article=="research"{[Original research]}else if article=="systematic-review"{[Systematic review]}else if article=="protocol"{[Study protocol]}else{[Clinical review]}])
    if has(g("short_title")){block(width:100%,[*Running title:* #g("short_title")])}
    article-info()
  }
  let abs-labs=((("abstract-background","abstract-purpose","abstract-objective"),[Objective]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-discussion",),[Discussion]),(("abstract-conclusion","abstract-conclusions"),[Conclusion]))
  let has-abstract()=has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) or has(s("trial-registration"))
  let capsule()={
    let known=("what-was-known","capsule-known").map(s).filter(has)
    let newer=("what-this-paper-adds","capsule-new").map(s).filter(has)
    if has(s("body")) or has(s("capsule-summary")) or known.len()>0 or newer.len()>0{
      head([Capsule Summary])
      if has(s("capsule-summary")){s("capsule-summary")}
      if known.len()>0 or not has(s("capsule-summary")){block(width:100%,[*What is already known*]);if known.len()>0{known.join(parbreak())}}
      if newer.len()>0 or not has(s("capsule-summary")){block(width:100%,[*What is new in the current study*]);if newer.len()>0{newer.join(parbreak())}}
    }
  }
  let abstracts()={
    if has-abstract(){
      head([Abstract]);if has(s("abstract")){s("abstract")}
      let fields=if article=="protocol"{(abs-labs.at(0),abs-labs.at(1),(("abstract-discussion","abstract-results","abstract-conclusion","abstract-conclusions"),[Discussion]))}else{abs-labs}
      for (ks,l) in fields{let v=ks.map(s).filter(has);if v.len()>0{if article=="clinical-review"{v.join(parbreak())}else{block(width:100%)[#strong[#l:] #v.join(parbreak())]}}}
      if has(s("trial-registration")){block(width:100%,s("trial-registration"))}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    capsule()
  }
  let body-text()={
    let done=false
    for n in nodes{
      if n.func()==heading and n.at("depth",default:1)==1 and article in ("research","systematic-review") and lower(n.body.at("text",default:"")) in ("conclusion","conclusions"){parbreak()}else{n}
      if not done and is-methods(n){
        if has(s("ethics")){block(width:100%,[*Ethics approval and consent:* #s("ethics")])}
        ai-disclosure()
        done=true
      }
    }
    if not done and has(s("ethics")){block(width:100%,[*Ethics approval and consent:* #s("ethics")])}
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
          let mark=numbering("a",counter("export-table-note").get().first())+")"
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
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
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Fig.]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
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
    source-art({body-text();s("figures");s("tables")})
    if part=="legends"{block(width:100%,strong([Figure Legends]));s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="legends")
    return
  }
  title-page()
  if part=="title"{return}
  if has-abstract() or meta.keywords_list.len()>0 or has(s("body")) or has(s("capsule-summary")){pagebreak(weak:true);abstracts()}
  if has(s("body")){pagebreak(weak:true)}
  if part=="complete"{body-text();s("figures");s("tables")}
  else{
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if f.kind==table{block(width:100%,[Table #n is provided after the references.])}else{block(width:100%,[Fig. #n is supplied separately.])}
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);block(width:100%)[Table is provided after the references.]}
    body-text();s("figures");s("tables")
  }
  if part!="complete"{supplement-index()}
  refs()
  context if part=="main" and query(<export-art>).any(x=>x.value.kind==table){
    pagebreak(weak:true);set par.line(numbering:none);separate-art(table)
  }
  context if has(s("figure-legends")) or (part=="main" and query(<export-art>).any(x=>x.value.kind==image)){
    pagebreak(weak:true);head([Figure Legends]);s("figure-legends");if part=="main"{separate-art(image,legends:true)}
  }
  if part=="complete"{if has(s("appendix")){pagebreak(weak:true);render-appendix()};if has(s("supplementary")){pagebreak(weak:true);head([Supplementary Materials]);s("supplementary")};sec("supplement-legends",[Supplementary captions])}else if ("appendix","supplementary","supplement-legends").any(k=>has(s(k))){block(width:100%)[Supplementary material is supplied separately.]}
}
