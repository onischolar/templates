#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("conflicts","ai-declaration"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:(inside:115pt,outside:100pt,top:116pt,bottom:100pt),header:context{
    let n=counter(page).get().first()
    if n>1{set text(size:9pt);set par(first-line-indent:0pt)
      if calc.odd(n){grid(columns:(1fr,auto),align(center,upper(g("short_title",d:meta.title))),str(n))}
      else{grid(columns:(auto,1fr),str(n),align(center,if meta.is_blind{upper(g("short_title",d:meta.title))}else{upper(a.map(x=>x.name).join(", "))}))}
    }
  },footer:context{if counter(page).get().first()==1{align(right,str(counter(page).get().first()))}})
  set text(font:("Palatino",)+latin-serif,size:11pt,lang:"en",region:"US",top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2.5pt,spacing:2.5pt,first-line-indent:14pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:2.5pt)
  show heading:set block(above:15pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let sec(k,l)=if has(s(k)){head(l);s(k)}
  let nameblock()=if a.len()>0{
    set par(justify:false,first-line-indent:0pt)
    set align(center)
    for x in a{
      block(width:100%,[#x.name#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}])
      let u=x.at("affiliation_list",default:()).map(y=>y.name).filter(has)
      if u.len()>0{block(u.join("; "))}
      for (label,v) in (("Address",x.at("address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:""))){
        if has(v){block([#label: #v])}
      }
      if x.at("corresponding",default:false){block([Corresponding author])}
    }
    s("contact-details")
  }
  let title()=if has(meta.title){block(width:100%,above:22pt,below:10pt,sticky:true,{set par(justify:false,first-line-indent:0pt);align(center,text(size:24pt,hyphenate:false,meta.title))})}
  let keyline()=if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    head([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2.5pt,entry-spacing:8pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let abstract()={sec("abstract",[Abstract])}
  let titlepage()={title();nameblock()}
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
    let all=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    let index=calc.max(0,int(calc.floor(g("display_index",d:0))))
    let items=if index==0 or legends{all}else{all.slice(calc.min(index - 1,all.len()),calc.min(index,all.len()))}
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
  if part=="cover"{title();if not meta.is_blind{nameblock();sec("cover-letter",[Cover letter]);sec("conflicts",[Conflicts of interest]);sec("ai-declaration",[AI disclosure])};return}
  if part=="supplement"{title();s("supplementary");return}
  if part=="figures"{
    set footnote.entry(separator:none);show footnote.entry:none
    source-art({s("body");s("figures");s("tables");render-appendix()})
    separate-art(image,only-art:true)
    return
  }
  block(width:100%,text(size:9pt)[Journal of Spatial Information Science])
  v(12pt)
  block(width:100%,text(size:10pt,smallcaps(g("article_type",d:"Research article"))))
  titlepage()
  if has(s("abstract")){block(width:100%,[#strong[Abstract:] #s("abstract")])}
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  s("body");s("tables");s("figures");render-appendix()
  if not meta.is_blind and (has(s("acknowledgements")) or has(s("funding"))){head([Acknowledgments]);s("acknowledgements");s("funding")}
  sec("ai-declaration",[AI disclosure]);refs()
  if part=="complete"{sec("supplementary",[Supporting material]);if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("conflicts",[Conflicts of interest])}}
  else{if has(s("supplementary")){block([Supporting material is supplied separately.])};if not meta.is_blind and (has(s("cover-letter")) or has(s("conflicts"))){block([Cover letter and competing interests are supplied separately.])}}
}
