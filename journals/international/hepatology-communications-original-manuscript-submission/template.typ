#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ethics","ai-declaration","competing-interests","funding","footnote-page","trial-registration","permissions"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8.7pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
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
      let degree=g("author_degrees").split(regex("; *")).at(i,default:"")
      block(width:100%,[#x.name#if has(degree){[, #degree]}#if has(marks(x)){super(marks(x))}#if x in equal and equal.len()>1{super("*")}])
      if has(x.at("present_address",default:"")){block(width:100%,[Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[#text("*") These authors contributed equally to this work.])}
    for x in a{
      if x.at("corresponding",default:false) or (not a.any(y=>y.at("corresponding",default:false)) and x==a.find(y=>has(y.at("email",default:"")))){
        block(width:100%,[#if x.at("corresponding",default:false){[Correspondence: ]}#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("phone",default:"")){[, #x.phone]}])
      }
    }
    if has(s("contact-details")){s("contact-details")}
  }
  let declaration(k,label,none-key:none,neg:[None declared.])={
    head(label)
    if has(s(k)){s(k)}else if none-key!=none and g(none-key,d:false){neg}
  }
  let title-page()={
    title();identities()
    if not meta.is_blind or has(s("funding")) or g("no_funding",d:false){declaration("funding",[Financial support and sponsorship],none-key:"no_funding",neg:[Financial support and sponsorship: none.])}
    if not meta.is_blind or has(s("competing-interests")) or g("no_competing_interests",d:false){declaration("competing-interests",[Conflicts of interest],none-key:"no_competing_interests",neg:[Conflicts of interest: nothing to report.])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let abs-labs=((("abstract-background","abstract-purpose","abstract-objective"),[Background]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusion]))
  let has-abstract()=has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k))))
  let abstracts()=if has-abstract(){
    head([Abstract]);if has(s("abstract")){s("abstract");parbreak()}
    for (ks,label) in abs-labs{let v=ks.map(s).filter(has);if v.len()>0{block(width:100%)[#strong[#label:] #v.join(parbreak())]}}
  }
  let body-with-ai()={
    let b=s("body")
    let nodes=b.at("children",default:(b,))
    let done=false
    for n in nodes{
      n
      if not done and n.func()==heading and lower(n.body.at("text",default:"")) in ("methods","materials and methods","material and methods","patients and methods"){
        if has(s("ethics")){block(width:100%,[*Ethics approval and consent:* #s("ethics")])}
        if has(s("trial-registration")){block(width:100%,[*Clinical trial registration:* #s("trial-registration")])}
        if has(s("ai-declaration")){block(width:100%,[*AI disclosure:* #s("ai-declaration")])}
        done=true
      }
    }
    if not done{sec("ethics",[Ethics approval and consent]);sec("trial-registration",[Clinical trial registration]);sec("ai-declaration",[AI disclosure])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);head([References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:18pt)}else{s("bib_manual")}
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
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Figure]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if caption!=none and kind==table{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if caption!=none and kind==image and legends{block(width:100%,above:15.6pt,caption)}
      if (legends or kind==table) and x.translated!=none{block(above:if legends{8.7pt}else{6pt},x.translated)}
      if (legends or kind==table) and x.note!=none{block(above:if legends{8.7pt}else{6pt},x.note)}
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
  let supplemental()={head([Supplemental Digital Content]);render-appendix();s("supplementary");sec("supplement-legends",[Supplemental Digital Content Legends])}
  let visual()={
    set page(width:960pt,height:540pt,margin:18pt,numbering:none)
    set text(font:("Arial",)+latin-sans,size:18pt)
    set par(leading:5pt,spacing:6pt)
    align(center,text(size:30pt,weight:"bold",if has(g("visual_title")){g("visual_title")}else{meta.title}))
    show figure.where(kind:image):f=>{
      let p=oni-parts(f)
      if p!=none{align(center,p.body);if p.title!=none{p.title};if p.note!=none{p.note}}
    }
    s("visual-abstract")
    if not meta.is_blind and has(g("visual_credit")){v(1fr);block(width:100%,align(right,text(size:13pt,[#g("visual_credit") | Hepatology Communications#if has(g("visual_year")){[ #g("visual_year")]}])))}
  }
  let cover()={
    title();if not meta.is_blind{identities();sec("cover-letter",[Cover Letter]);if has(s("cover-ai-declaration")){sec("cover-ai-declaration",[AI disclosure])}else{sec("ai-declaration",[AI disclosure])}}
  }
  if part=="cover"{cover();return}
  if part=="visual-abstract"{visual();return}
  if part=="supplement"{title();if not meta.is_blind and a.len()>0{a.first().name};supplemental();refs();return}
  if part in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({body-with-ai();s("figures");s("tables")})
    if part=="legends"{set par(leading:15.6pt,spacing:15.6pt);head([Figure Legends]);s("figure-legends");separate-art(image,legends:true)}
    else{separate-art(if part=="tables"{table}else{image})}
    return
  }
  title-page()
  if has(s("footnote-page")) or has(s("abbreviations")){sec("footnote-page",[Footnotes]);sec("abbreviations",[List of Abbreviations])}
  if has-abstract(){pagebreak(weak:true);abstracts()}
  if has(s("body")){pagebreak(weak:true)}
  if part in ("main","complete"){body-with-ai();s("figures");s("tables")}
  else{
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        block(width:100%,[#f.supplement #n is supplied separately.])
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);block(width:100%)[Table is supplied separately.]}
    body-with-ai();s("figures");s("tables")
  }
  if part!="complete"{supplement-index()}
  if not meta.is_blind and (has(s("body")) or has(s("acknowledgements")) or has(s("presentation"))){
    head([Acknowledgements])
    if has(s("acknowledgements")){block(width:100%,[*Assistance with the study:* #s("acknowledgements")])}else if g("no_assistance",d:false){block(width:100%)[Assistance with the study: none.]}
    if has(s("presentation")){block(width:100%,[*Presentation:* #s("presentation")])}else if g("no_presentation",d:false){block(width:100%)[Presentation: none.]}
  }
  sec("permissions",[Permissions])
  refs()
  context if has(s("figure-legends")) or (part=="revision" and query(<export-art>).any(x=>x.value.kind==image)){
    pagebreak(weak:true);set par(leading:15.6pt,spacing:15.6pt)
    head([Figure Legends]);s("figure-legends");if part=="revision"{separate-art(image,legends:true)}
  }
  if part=="complete"{
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplement-legends")){pagebreak(weak:true);supplemental()}
    if has(s("visual-abstract")){pagebreak(weak:true);visual()}
    if not meta.is_blind and (has(s("cover-letter")) or has(s("cover-ai-declaration"))){pagebreak(weak:true);cover()}
  }else{
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplement-legends")){block(width:100%)[Supplemental digital content is supplied separately.]}
    if has(s("visual-abstract")){block(width:100%)[Visual abstract is supplied separately.]}
  }
}
