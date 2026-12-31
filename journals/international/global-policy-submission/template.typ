#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("acknowledgements","funding","ethics","data-availability","conflicts","ai-declaration","author-contributions","permission"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",hyphenate:false,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:7.15pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let sec(k,l)=if has(s(k)){head(l);s(k)}
  let nameblock()=if a.len()>0{
    for x in a{
      block(width:100%,[#x.name#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}])
      let u=x.at("affiliation_list",default:()).map(y=>y.name).filter(has)
      if u.len()>0{block(u.join("; "))}
      for (label,v) in (("Address",x.at("address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:""))){
        if has(v){block([#label: #v])}
      }
      if x.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
    s("contact-details")
  }
  let title()=if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
  let keyline()=if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);head([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let abstract()={
    let parts=(("abstract-intro",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      head([Abstract]);s("abstract")
      for (k,label) in parts{if has(s(k)){block([#strong(label): #s(k)])}}
    }
  }
  let titlepage()={title();nameblock()}
  let statements()={
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding]);sec("author-contributions",[Author contributions])}
    sec("ethics",[Ethics approval]);sec("conflicts",[Conflicts of interest]);sec("permission",[Permissions])
    if has(s("body")) or has(s("abstract")) or has(s("data-availability")){head([Data availability statement]);s("data-availability")}
    sec("ai-declaration",[AI disclosure])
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
  let content-all()={s("body");s("figures");s("tables");render-appendix()}
  if part=="title"{titlepage();statements();return}
  if part=="supplement"{title();s("supplementary");return}
  if part in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art(content-all())
    if part=="legends"{head([Figure legends]);s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="legends",only-art:part=="figures")
    return
  }
  title()
  if not meta.is_blind and (a.len()>0 or has(s("contact-details"))){nameblock();statements();pagebreak(weak:true);title()}
  abstract();keyline()
  if (g("article_type",d:"research")=="research" and (has(s("body")) or has(s("abstract")))) or has(s("policy-implications")){head([Policy Implications]);s("policy-implications")}
  if part=="revision"{
    show figure:f=>context{
      let p=oni-parts(f)
      if p!=none and f.kind in (image,table){
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        block(width:100%,[#f.supplement #n is supplied separately.])
      }else{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);block([Table is supplied separately.])}
    content-all()
  }else{content-all()}
  if meta.is_blind{statements()}
  refs()
  if part=="revision"{head([Figure legends]);s("figure-legends");separate-art(image,legends:true)}
  else{sec("figure-legends",[Additional figure legends])}
  if part=="complete"{sec("supplementary",[Supporting information])}
  else if has(s("supplementary")){block([Supporting information is supplied separately.])}
}
