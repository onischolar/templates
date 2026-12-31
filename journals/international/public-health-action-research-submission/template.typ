#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("manuscript","complete","title-page","cover","biography")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  let leading=if g("spacing")=="one-and-half"{8.7pt}else{15.6pt}
  set par(justify:false,first-line-indent:0pt,leading:leading,spacing:leading)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document" ) if mode=="manuscript" and meta.at("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:leading,below:leading,sticky:true)
  show heading.where(level:1):it=>block(width:100%,sticky:true,strong(upper(it.body)))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5)):set text(weight:"regular")
  set figure(gap:6pt)
  set figure.caption(position:top)
  show figure:set block(above:leading,below:leading)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:leading,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:.45in)}else{s("bib_manual")}
  }
  let title-declarations()={field([Acknowledgments],s("acknowledgements"));field([Ethical considerations],s("ethics"));field([Conflicts of interest],s("conflict-of-interest"));field([Funding],s("funding"));field([Author contributions],s("author-contributions"));field([Consent],s("consent"));field([Consent for publication],s("consent-publication"));field([Data availability],s("data-availability"))}
  let titlepage(decl:true)={
    set par(first-line-indent:0pt)
    title()
    if named {
      for (i,a) in authors.enumerate(){
        [#a.name];parbreak()
        for u in units(a){u;parbreak()}
        if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      }
      pair([Address],g("correspondence_address"));pair([Telephone],g("correspondence_phone"));pair([Running head],g("running_title"));pair([Word count],g("word_count"));pair([Keywords],meta.keywords_list.join("; "))
      if decl {title-declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    if has(s("abstract")) or ("abstract-setting","abstract-objective","abstract-design","abstract-results","abstract-conclusions",).any(k=>has(s(k))){heading(numbering:none)[Summary];s("abstract");parbreak();pair([Setting],s("abstract-setting"));pair([Objective],s("abstract-objective"));pair([Design],s("abstract-design"));pair([Results],s("abstract-results"));pair([Conclusion],s("abstract-conclusions"))}
    
    
  }
  let method-notes(level:2)={field([Data quality],s("data-quality"),level:level);field([Ethics approval],s("anonymous-ethics"),level:level);field([Informed consent],s("anonymous-consent"),level:level)}
  let content-body()={
    field([Introduction],s("introduction"))
    field([Study population, design and methods],s("methods"))
    if has(s("methods")){method-notes()}
    let contents=s("body")
    let titles=([Study population, design and methods],[Methods],[METHODS],[Method],[Materials and Methods],[Materials and methods],[Methodology],[Design and methods])
    let is-method(el)=el.func()==heading and el.at("body",default:none) in titles
    let parts=if has(contents){contents.at("children",default:(contents,))}else{()}
    let in-body=parts.any(is-method)
    if has(contents){
      let combined=[]
      let level=none
      let inserted=false
      for el in parts{
        if level!=none and el.func()==heading and el.depth<=level and not inserted{combined+=method-notes(level:level+1);inserted=true}
        combined+=el
        if not has(s("methods")) and is-method(el) and level==none{level=el.depth}
      }
      if level!=none and not inserted{combined+=method-notes(level:level+1)}
      combined;parbreak()
    }
    if not has(s("methods")) and not in-body{method-notes(level:1)}
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
  }
  let art-n(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record-art(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=art-n(f)
    pdf.artifact([#metadata((kind:f.kind,n:n,lab:if f.numbering!=none{numbering(f.numbering,n)}else{none},numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode not in ("figures","tables") {block(width:100%,align(center,[#f.supplement #if f.numbering!=none{numbering(f.numbering,n)} appears after References.]))}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,n:none,lab:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>#if mode not in ("figures","tables") {[Unnumbered table appears after References.]}])

  let replay(kind,legends:false,images-only:false)=context{
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (i>0 or mode=="manuscript"){pagebreak(weak:true)}

      let caption=if item.n!=none {block(width:100%,below:6pt,sticky:kind==table,[#strong[#item.supplement #item.lab.] #if item.title!=none{item.title}])}
      if legends {caption;} else if kind==table {caption;item.body} else if images-only {if item.n!=none{block([#item.supplement #item.lab])};align(center,item.body)} else {align(center,item.body);caption;}
      if not images-only or kind==table {
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        if item.footnotes!=none{item.footnotes}
      }
    }
  }
  let appendix(visible:true)=if has(s("appendix")){
    if visible{pagebreak(weak:true)}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"Appendix A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A.1",counter(heading).get().at(0,default:1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().at(0,default:1),n))])
    show heading.where(level:1):h=>context{let letter=numbering("A",counter(heading).get().at(0,default:1));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);if visible{block(width:100%,above:leading,below:leading,sticky:true,align(center,[#strong[Appendix #letter]#linebreak()#strong(h.body)]))}}
    s("appendix");parbreak()
  }
  let artwork()={
    set footnote.entry(separator:none)
    show footnote.entry:entry=>context{if not query(<source-footnote>).any(m=>m.value==entry.note.location()){entry}}
    title()
    replay(if mode=="figures"{image}else{table},images-only:mode=="figures" and false)
    {
      show figure:f=>if (mode=="figures" and f.kind==image) or (mode=="tables" and f.kind==table){record-art(f)}
      show table:t=>if mode=="tables"{record-table(t)}
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({for k in ("introduction","methods","body","results","discussion","conclusions",if mode=="figures"{"figures"}else{"tables"}){s(k)};appendix(visible:false)})
    }
  }
  let print-body()={
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
    content-body()
  }
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let sup-present=("supplementary","supplementary-references").any(k=>has(s(k)))
  if mode=="title-page"{titlepage()}
  else if mode=="cover" {titlepage(decl:false);if named{field([Cover letter],s("cover-letter"));field([Ethical approval],s("ethics"));field([Conflict of interest],s("conflict-of-interest"))}}
  else if mode=="supplement"{title();field([Supplementary material],[]);supplement();refs()}
  else if mode in ("figures","tables") {artwork()}
  else {
    if named{titlepage(decl:false);if ("abstract","body","methods","introduction").any(k=>has(s(k))){pagebreak(weak:true)}}else{title()}
    abstract-part();pagebreak(weak:true)
    print-body()
    if named{field([Acknowledgements],s("acknowledgements"));field([Funding],s("funding"));field([Author contributions],s("author-contributions"));field([Conflicts of interest],s("conflict-of-interest"))}
    field([AI use declaration],s("ai-disclosure"));field([Data availability],s("data-availability"));if named{field([Ethics approval],s("ethics"));field([Consent],s("consent"));field([Consent for publication],s("consent-publication"))}
    refs()
    replay(table);s("tables");replay(image);s("figures");field([Figure legends],s("figure-legends"))
    appendix()
    if sup-present {if complete {pagebreak(weak:true);supplement()}else{block(width:100%)[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}}
  }
}
