#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ai-declaration","ethics","data-availability","competing-interests","funding","trial-registration","consent-participate"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  let ko=meta.lang_code=="ko"
  let lead=if ko{7.25pt}else{15.6pt}
  let sz=if ko{10pt}else{12pt}
  set page(paper:"a4",margin:if ko{25mm}else{1in},numbering:"1",number-align:bottom+center)
  set text(font:if ko{("Malgun Gothic",)+latin-sans}else{("Times New Roman",)+latin-serif},size:sz,lang:if ko{"ko"}else{"en"},hyphenate:false,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"normal")
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:6pt)
  set table(align:left+top,stroke:(x:none,y:.45pt),inset:(x:5pt,y:7.15pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let title(english:false)={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:sz,if english and ko and has(g("title_en")){g("title_en")}else{meta.title}));if has(g("subtitle")){block(width:100%,g("subtitle"))}}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    for (i,x) in a.enumerate(){
      let degree=""
      block(width:100%,[#x.name#if has(degree){[, #degree]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false) or (not a.any(y=>y.at("corresponding",default:false)) and x==a.first()){super("*")}#if x in equal{super("†")}])
      if ko and has(g("author_names_en").split(regex(" *; *")).at(i,default:"")){block(width:100%,g("author_names_en").split(regex(" *; *")).at(i))}
      if ko and has(g("affiliations_en").split(regex(" *; *")).at(i,default:"")){block(width:100%,g("affiliations_en").split(regex(" *; *")).at(i))}
      if has(x.at("present_address",default:"")){block(width:100%,[Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[† #equal.map(x=>x.name).join(", ") contributed equally.])}
    for x in a{
      if x.at("corresponding",default:false) or (not a.any(y=>y.at("corresponding",default:false)) and x==a.first()){
        block(width:100%,[#if x.at("corresponding",default:false) or (not a.any(y=>y.at("corresponding",default:false)) and x==a.first()){[Correspondence: ]}#if ko and has(g("author_names_en").split(regex(" *; *")).at(a.position(y=>y==x),default:"")){g("author_names_en").split(regex(" *; *")).at(a.position(y=>y==x))}else{x.name}#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("phone",default:"")){[, #x.phone]}])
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
    if has(s("body")) or vals.len()>0 or negative or na-names.any(x=>x in na){
      head(label)
      if vals.len()>0{vals.join(parbreak())}else if negative{negative-text}else if na-names.any(x=>x in na){[Not applicable.]}
    }
  }
  let declarations()={
    head([Disclaimers])
    [*Authors’ contributions:* ];if not meta.is_blind{let v=("author-contributions","credit").map(s).filter(has);v.join(parbreak())}
    parbreak()
    [*Conflict of Interest:* ];if has(s("competing-interests")){s("competing-interests")}else if g("no_competing_interests",d:false){[The author(s) declared no conflict of interest.]}
    parbreak()
    [*Funding:* ];if has(s("funding")){s("funding")}else if g("no_funding",d:false){[None]}
    parbreak()
    [*Data availability:* ];s("data-availability")
    parbreak()
    [*Acknowledgements:* ];if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}else if g("no_acknowledgements",d:false){[None]}
    parbreak()
    [*AI Disclosure:* ];if has(s("ai-declaration")){s("ai-declaration")}else if g("no_ai_used",d:false){[None]}
    if not meta.is_blind and has(s("disclaimer")){parbreak();s("disclaimer")}
  }
  let title-page()={
    set page(margin:25mm)
    title();if ko and has(g("title_en")){block(width:100%,strong(g("title_en")))}
    if has(g("short_title")){block(width:100%,[*Running head:* #g("short_title")])}
    identities()
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.sorted(key:lower).join("; ")])}
    if ko and has(g("keywords_ko")){block(width:100%,[*주요어:* #g("keywords_ko")])}
    if a.len()>0 or has(s("body")) or has(s("abstract")){declarations()}
  }
  let abs-labs=((("abstract-background","abstract-purpose","abstract-objective"),[Purpose]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions","abstract-discussion"),[Conclusion]))
  let has-abstract()=has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) or has(s("trial-registration"))
  let abstracts()={
    if has-abstract(){
      head([Abstract]);if has(s("abstract")){s("abstract")}
      for (ks,l) in abs-labs{let v=ks.map(s).filter(has);if v.len()>0{if false{v.join(parbreak())}else{block(width:100%)[#strong[#l:] #v.join(parbreak())]}}}
      if has(s("trial-registration")){block(width:100%,s("trial-registration"))}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.sorted(key:lower).join("; ")])}
  }
  let body-text()={
    let done=false
    for n in nodes{
      n
      if not done and is-methods(n){
        if has(s("ethics")){block(width:100%,stroke:.5pt,inset:6pt,[*Ethics statement:* #s("ethics")])}
        done=true
      }
    }
    if not done and has(s("ethics")){block(width:100%,stroke:.5pt,inset:6pt,[*Ethics statement:* #s("ethics")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);head([References]);if has(s("bibliography")){render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:18pt)}else{s("bib_manual")}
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
          let idx=counter("export-table-note").get().first()
          let symbols=("†","‡","§","ǁ","¶","#")
          let mark=symbols.at(calc.rem(idx - 1,6))*(calc.floor((idx - 1)/6)+1)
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
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Fig.]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:if legends{lead}else{6pt},caption)}
      if (legends or kind==table) and x.translated!=none{block(above:if legends{lead}else{6pt},x.translated)}
      if (legends or kind==table) and x.note!=none{block(above:if legends{lead}else{6pt},x.note)}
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
  if part=="cover"{set page(numbering:none);title();if not meta.is_blind{identities();sec("cover-letter",[Cover letter]);if has(s("ai-cover-disclosure")){sec("ai-cover-disclosure",[AI disclosure])}else if has(s("ai-declaration")){sec("ai-declaration",[AI disclosure])}else if g("no_ai_used",d:false){head([AI disclosure]);[None]}};return}
  let summary-items=(("summary-known",[What is already known about this topic?]),("summary-adds",[What this paper adds]),("summary-implications",[Implications for practice, education and/or policy]))
  let summary()={head([Summary statement]);for (k,label) in summary-items{if has(s(k)){block(width:100%,strong(label));s(k)}}}
  let main-present=has-abstract() or meta.keywords_list.len()>0 or ("body","bibliography","bib_manual","figures","tables","appendix","supplementary","figure-legends").any(k=>has(s(k))) or summary-items.any(x=>has(s(x.first())))
  if not meta.is_blind{title-page();if main-present{pagebreak(weak:true)}}else if not main-present{title()}
  if not main-present{return}
  if has-abstract() or meta.keywords_list.len()>0{title(english:true);abstracts();if has(s("body")) or summary-items.any(x=>has(s(x.first()))){pagebreak(weak:true)}}
  if summary-items.any(x=>has(s(x.first()))){summary();if has(s("body")){pagebreak(weak:true)}}
  if has(s("body")){title()};{
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    body-text();s("figures");s("tables")
  }
  if part!="complete"{supplement-index()}
  refs()
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image)}
  if has(s("figure-legends")){pagebreak(weak:true);head([Figure legends]);s("figure-legends")}
  if part=="complete"{
    if has(s("appendix")){pagebreak(weak:true);render-appendix()}
    if has(s("supplementary")){pagebreak(weak:true);head([Supplementary Materials]);s("supplementary")}
    sec("supplement-legends",[Supplementary captions])
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter]);s("cover-letter");sec("ai-cover-disclosure",[AI disclosure])}
  }else if ("appendix","supplementary","supplement-legends").any(k=>has(s(k))){block(width:100%)[Supplementary materials are supplied separately.]}
}
