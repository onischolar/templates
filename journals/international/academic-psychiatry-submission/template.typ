#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=15.6pt
  let kind=m("article_type",default:"empirical")
  let abs-types=("empirical","brief","review","bibliography")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig])
  
  show footnote.entry:e=>context if not query(<acps-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<acps-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<acps-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).slice(0,calc.min(1,a.at("affiliation_list",default:()).map(u=>u.name).filter(has).len()))
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let signatures(details:false)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(str(orgs.position(x=>x==units(a).first())+1))}]).join([ – ])
      parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{c=authors.filter(a=>has(a.at("email",default:"")))}
      if c.len()>0{field([Corresponding author:],c.first().name);field([Email:],c.first().at("email",default:""))}
    }
  }
  let details()={
    title()
    signatures(details:true)
    if named{
      part("acknowledgements",[Acknowledgments])
      part("funding",[Funding Sources])
      part("data-availability",[Data Availability])
      if has(s("ai-disclosure")){part("ai-disclosure",[AI acknowledgment])}
      heading(numbering:none,[Declarations])
      field([Disclosure:],if has(s("competing-interests")){s("competing-interests")}else if m("conflict_status")=="none"{if authors.len()==1{[The author declares no conflict of interest.]}else{[On behalf of all authors, the corresponding author states that there is no conflict of interest.]}}else{none})
      if not has(s("competing-interests")) and m("conflict_status")!="none"{strong([Disclosure:]);parbreak()}
      part("ethics",[Ethical considerations])
    }
  }
  let abstract()={
    let pairs=(("abstract-objective",[Objective:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    let filled=has(s("abstract")) or pairs.any(p=>has(s(p.first())))
    if filled{
      if kind in abs-types or mode=="complete"{
        heading(numbering:none,[Abstract])
        if has(s("abstract")){s("abstract");parbreak()}
        for (k,l) in pairs{field(l,s(k))}
      }else{[The abstract is not included in this article type; view it in the complete manuscript.];parbreak()}
    }
    if meta.keywords_list.len()>0{
      if kind in abs-types or mode=="complete"{field([Keywords:],meta.keywords_list.join(", "))}
      else{[Keywords are not included in this article type; view them in the complete manuscript.];parbreak()}
    }
  }
  let clean-body()=s("body")
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<acps-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied separately.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<acps-art> #if not only and markers{[Unnumbered table is supplied separately.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<acps-source-note>])}
      doc
    }else{
      show footnote:f=>context{pdf.artifact([#metadata((loc:f.location(),))<acps-endnote>]); [ (#f.body)]}
      doc
    }
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<acps-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#if kind==image{[Fig]}else{[Table]} #p.n* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("acps-note").update(0)
      {
        show footnote:f=>{counter("acps-note").step();context{let n=numbering("a",counter("acps-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<acps-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<acps-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let supp()={
    title()
    part("supplementary",[Supplementary material])
    if mode=="supplement"{refs()}
  }
  if mode=="figures"{capture({clean-body();s("appendix");s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture({clean-body();s("appendix");s("tables");s("figures")},only:true);replay(table)}
  else if mode=="title"{details()}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter])}}
  else{
    if mode=="complete"{details();pagebreak(weak:true)}
    title()
    if named and mode=="main"{signatures()}
    abstract()
    {
      show heading.where(level:1):h=>if h.body in ([Introduction],[Background]){none}else{h}
      capture(clean-body())
    }
    if has(safe("ethics")) and mode!="complete"{part(if named{"ethics"}else{"ethics-blind"},[Ethical safeguards])}
    if has(safe("ai-disclosure")) and mode!="complete"{part(if named{"ai-disclosure"}else{"ai-disclosure-blind"},[AI disclosure])}
    if has(s("appendix")){pagebreak(weak:true);capture(appendices())}
    capture({s("tables");s("figures")},markers:false)
    refs()
    context if query(<acps-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure captions]);replay(image,graphics:false);s("figure-legends")
    }
    if mode=="complete"{
      context if query(<acps-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<acps-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
    }else if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
  }
}
