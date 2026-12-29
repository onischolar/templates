#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  let symbol(n)=("*","†","§","¶").at(calc.rem(n - 1,4))*(calc.floor((n - 1)/4)+1)
  set footnote(numbering:symbol)
  show footnote:f=>context {
    if counter(footnote).at(f.location()).first()==1{
      show super:x=>if x.body==text("*"){x.body}else{x}
      f
    }else{f}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none and h.body not in ([Acknowledgement],[Acknowledgments],[References],[Acknowledgements]){numbering(h.numbering,..counter(heading).at(h.location()));[ ]} #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}]))
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure: set block(above:12pt,below:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let degrees=str(g("author_degrees")).split(regex("\\s*;\\s*"))
  let author-line()={
    if authors.len()>0{
      authors.enumerate().map(((i,a))=>[#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([; ])
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
  }
  let title-page()={
    title()
    if named{
      author-line()
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      pair([Address],g("correspondence_address"))
      pair([Telephone],g("telephone"))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
    }
  }
  let abstract-page()={
    if has(s("abstract")) or ("problem-condition","reporting-period","system-description","abstract-results","interpretation","public-health-action").any(k=>has(s(k))){
      heading(numbering:none,if g("report_type")=="recommendations"{[Summary]}else{[Abstract]})
      s("abstract")
      parbreak()
      for (k,label) in (("problem-condition",[Problem/Condition]),("reporting-period",[Reporting Period]),("system-description",[Description of System]),("abstract-results",[Results]),("interpretation",[Interpretation]),("public-health-action",[Public Health Action])){pair(label,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let section(k,label)=if has(s(k)){
    let body=s(k)
    let nodes=body.at("children",default:(body,))
    if not nodes.any(n=>n.func()==heading and n.depth==1){heading(numbering:none,label)}
    body
    parbreak()
  }
  let sections()={section("introduction",[Introduction]);section("methods",[Methods]);s("body");section("conclusion",[Conclusions])}
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[is supplied separately. Choose Export file → Separate tables.]}else{[is supplied separately. Choose Export file → Separate figures.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){
    if counter(footnote).at(e.note.location()).first()==1{
      show super:x=>if x.body==text("*"){x.body+h(0.15em)}else{x}
      e
    }else{e}
  }
  let table-with-notes(body,i,note:none)={
    set par(leading:1.8pt,spacing:1.8pt)
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let mark=symbol(index)
          [#if mark=="*"{mark}else{super(mark)}#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#if item.value.mark=="*"{item.value.mark}else{super(item.value.mark)} #item.value.body])}
    }
  }
  let replay(kind,legends:false,caption-only:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table and not caption-only or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        if not caption-only{table-with-notes(p.body,i,note:p.note)}
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="supplement"{title();supplement();field([Supplementary appendix],s("appendix"));refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    title-page()
    abstract-page()
    capture(combined())
    if named{field([Acknowledgments],s("acknowledgements"))}
    field([Funding],fund)
    if has(s("body")) or has(conflict-value){heading(numbering:none,[Conflict of interest]);conflict-value;parbreak()}
    field([Attribution],s("ai-disclosure"))
    refs()
    if mode=="complete"{context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,if mode=="complete"{[Figures and legends]}else{[Figure legends]})
      replay(image,legends:false);field([Additional figure captions],s("figure-legends"))
    }}else{if has(s("figure-legends")){[Figure captions are supplied separately. Choose Export file → Figure legends.];parbreak()}}
    if mode=="complete"{supplement();field([Supplementary appendix],s("appendix"))}else{
      if has(s("supplementary")) or has(s("supplementary-caption")) or has(s("appendix")){[Supporting information is submitted separately. Choose Export file → Supplementary material.];parbreak()}
    }
  }
}
