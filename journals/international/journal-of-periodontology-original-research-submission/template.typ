#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ethics","ai-declaration","data-availability"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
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
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let symbols=("*","†","‡","§","‖","¶","#")
  let mark(i)=symbols.at(calc.rem(i,symbols.len()))*(calc.floor(i/symbols.len())+1)
  let marks(x)=units(x).map(u=>mark(orgs.position(v=>v.name==u.name))).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let title()={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:12pt,meta.title))}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    for (i,x) in a.enumerate(){
      let degree=g("author_degrees").split(regex("; *")).at(i,default:"")
      block(width:100%,[#x.name#if has(degree){[, #degree]}#if has(marks(x)){super(marks(x))}])
      if has(x.at("present_address",default:"")){block(width:100%,[Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(mark(i)) #u.name])}
    if equal.len()>1{block(width:100%,[#equal.map(x=>x.name).join(", ") contributed equally.])}
    for x in a{
      if x.at("corresponding",default:false) or (not a.any(y=>y.at("corresponding",default:false)) and x==a.find(y=>has(y.at("email",default:"")))){
        block(width:100%,[#if x.at("corresponding",default:false){[Correspondence: ]}#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("phone",default:"")){[, #x.phone]}])
      }
    }
    if has(s("contact-details")){s("contact-details")}
  }
  let title-page()={
    title();identities()
    if has(g("short_title")){block(width:100%,[*Running title:* #g("short_title")])}
    if not meta.is_blind{
      if has(s("acknowledgements")) or has(s("funding")){head([Acknowledgments]);s("acknowledgements");if has(s("funding")){block(width:100%,[*Funding:* #s("funding")])}}
      head([Conflicts of Interest]);s("competing-interests")
      if not has(s("competing-interests")) and g("no_competing_interests",d:false){[None declared.]}
    }
    sec("plain-language-finding",[Plain Language Summary of Key Finding],required:true)
    for (k,l) in (("word_count",[Word count]),("figure_count",[Figures]),("table_count",[Tables]),("reference_count",[References])){block(width:100%,[#strong(l): #g(k)])}
  }
  let abstracts()={
    let fields=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))){
      head([Abstract]);if has(s("abstract")){s("abstract")}
      for (k,l) in fields{if has(s(k)){block(width:100%,[#strong(l): #s(k)])}}
    }
    if has(s("trial-registration")){block(width:100%,[*Trial registration:* #s("trial-registration")])}
    if has(s("body")) or has(s("plain-language-summary")){sec("plain-language-summary",[Plain Language Summary],required:true)}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let body-with-ai()={
    let b=s("body")
    let nodes=b.at("children",default:(b,))
    let done=false
    for n in nodes{
      n
      if not done and n.func()==heading and lower(n.body.at("text",default:"")) in ("methods","materials and methods","material and methods","patients and methods"){
        if has(s("ethics")){block(width:100%,[*Ethics and consent:* #s("ethics")])}
        if has(s("ai-declaration")){block(width:100%,[*AI disclosure:* #s("ai-declaration")])}
        done=true
      }
    }
    if not done{sec("ethics",[Ethics and consent]);sec("ai-declaration",[AI Disclosure])}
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
  let supporting()={head([Supporting Information]);render-appendix();s("supplementary");sec("supplement-legends",[Supporting Information Legends])}
  if part=="graphical-abstract"{
    set page(width:12cm,height:12cm,margin:6mm,numbering:none)
    show figure.where(kind:image): f=>{
      let p=oni-parts(f)
      if p!=none{p.body}else{f.body}
    }
    align(center+horizon,s("graphical-abstract"));return
  }
  if part=="cover"{title();head([Cover Letter]);if not meta.is_blind{s("cover-letter")};return}
  if part=="supplement"{title();supporting();refs();return}
  if part in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({body-with-ai();s("figures");s("tables")})
    if part=="legends"{head([Figure Legends]);s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="legends")
    return
  }
  title-page()
  if part=="title"{return}
  if has(s("body")) or has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))) or meta.keywords_list.len()>0{pagebreak(weak:true);abstracts()}
  if has(s("body")){pagebreak(weak:true)}
  {
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        if part!="revision" and f.kind==image{f}else{
          pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
          if part=="revision"{block(width:100%,[#f.supplement #n is supplied separately.])}
        }
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);if part=="revision"{block(width:100%)[Table is supplied separately.]}}
    body-with-ai();s("figures");s("tables")
    if part=="complete"{render-appendix()}else{supplement-index()}
  }
  if has(s("body")) or has(s("data-availability")){sec("data-availability",[Data Availability Statement],required:true)}
  refs()
  if part!="revision"{context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);separate-art(table)}}
  context if has(s("figure-legends")) or (part=="revision" and query(<export-art>).any(x=>x.value.kind==image)){pagebreak(weak:true);head([Figure Legends]);s("figure-legends");if part=="revision"{separate-art(image,legends:true)}}
  sec("video-legends",[Video Legends])
  if part=="complete" and (has(s("supplementary")) or has(s("supplement-legends"))){pagebreak(weak:true);head([Supporting Information]);s("supplementary");sec("supplement-legends",[Supporting Information Legends])}
  else if has(s("appendix")) or has(s("supplementary")) or has(s("supplement-legends")){block(width:100%)[Supporting information is supplied separately.]}
  if part=="complete" and has(s("graphical-abstract")){sec("graphical-abstract",[Graphical Abstract])}
  else if has(s("graphical-abstract")){block(width:100%)[The graphical abstract is supplied separately.]}
}
