#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  set page(paper:"us-letter",margin:1.5in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.45in)}else{s("bib_manual")}
  }
  let declarations()={
    field([Acknowledgments],s("acknowledgements"))
    if named {heading(numbering:none)[Author Contributions];s("author-contributions");s("credit");parbreak()}
    heading(numbering:none)[Statements and Declarations]
    for (lab,k) in (([Ethical considerations],"ethics"),([Consent to participate],"consent"),([Consent for publication],"consent-publication"),([Declaration of conflicting interest],"conflict-of-interest"),([Funding statement],"funding"),([Data availability],"data-availability")) {
      heading(level:2,numbering:none,lab)
      if has(s(k)){s(k)} else if k=="ethics" and g("ethics_status")=="not-required" {[Ethical approval was not required.]} else if k=="funding" and g("funding_status")=="none" {[The authors received no financial support for the research, authorship, or publication of this article.]} else if k=="conflict-of-interest" and g("conflict_status")=="none" {[The authors declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]} else {[Not applicable]}
      parbreak()
    }
    field([AI use declaration],s("ai-disclosure"))
  }
  let title-declarations()=if true{declarations()}
  let titlepage(decl:true)={
    set page(numbering:none)
    title()
    if named {
      for (i,a) in authors.enumerate(){
        [#a.name];parbreak()
        for u in units(a){u;parbreak()}
        if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      }
      pair([Address],g("correspondence_address"));pair([Telephone],g("correspondence_phone"))
      if decl {title-declarations()}
    }
  }
  let abstract-part()={
    field([Abstract],s("abstract"))
    pair([Trial registration],g("trial_registration"))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let method-notes(level:2)={field([Ethics approval],s("anonymous-ethics"),level:level);field([Informed consent],s("anonymous-consent"),level:level)}
  let content-body()={
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
    if has(s("methods")){method-notes()}
    let contents=s("body")
    let titles=([Methods],[METHODS],[Method],[Materials and Methods],[Materials and methods],[Methodology],[Design and methods])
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
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,n:none,lab:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>#if mode not in ("figures","tables") {[]}])

  let replay(kind,legends:false,images-only:false)=context{
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (i>0 or mode=="manuscript"){pagebreak(weak:true)}

      let caption=if item.n!=none {block(width:100%,below:6pt,sticky:kind==table or legends,[#strong[#item.supplement #item.lab.] #if item.title!=none{item.title}])}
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
    show heading.where(level:1):h=>context{let letter=numbering("A",counter(heading).get().at(0,default:1));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);if visible{block(width:100%,above:15.6pt,below:15.6pt,sticky:true,strong([Appendix #letter. #h.body]))}}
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
  else if mode=="cover" {title();if named{field([Cover letter],s("cover-letter"));}}
  else if mode=="biography" {if named{title();let bios=s("author-biographies");if has(bios){let parts=bios.at("children",default:(bios,));for (i,p) in parts.enumerate(){if i>0 and p.func()==heading and p.at("depth",default:1)==1{pagebreak(weak:true)};p}}}}
  else if mode=="supplement"{title();field([Supplementary material],[]);supplement();refs()}
  else if mode in ("figures","tables") {artwork()}
  else {
    if named{titlepage();if ("abstract","body","methods","introduction").any(k=>has(s(k))){pagebreak(weak:true);counter(page).update(1)}}else{title()}
    abstract-part()
    print-body()
    if meta.is_blind{field([AI use declaration],s("anonymous-ai-declaration"))}
    refs()
    s("tables");s("figures");field([Figure legends],s("figure-legends"))
    appendix()
    if sup-present {if complete {pagebreak(weak:true);supplement()}else{block(width:100%)[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}}
    if named and has(s("author-biographies")){if complete{pagebreak(weak:true);field([Author biographies],s("author-biographies"))}else{[Author biographies are supplied separately. Select Export mode → Author biographies.]}}
  }
}
