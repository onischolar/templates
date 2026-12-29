#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","formatted","title","complete","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=""
    grid(columns:(1fr,auto),column-gutter:12pt,if has(rt) and counter(page).get().first()>1{text(rt)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    if c.kind==table{
      if c.numbering!=none{[#c.supplement #context c.counter.display(c.numbering)];linebreak()}
      emph(c.body)
    }else{[#if c.numbering!=none{emph([#c.supplement #context c.counter.display(c.numbering).])} #c.body]}
  }))
  set table(align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
  }
  let declarations()=if named{
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    sect("Author contributions","author-contributions")
    let fields=(("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability"),("Permissions","permissions"),("AI use declaration","ai-declaration"))
    if fields.any(x=>available(x.at(1))){
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in fields{if available(k){heading(level:2,numbering:none,label);s(k);parbreak()}}
    }
  }
  let titlepage()={
    title()
    author-block()
    
    declarations()
  }
  let abs()={
    let fields=(("Introduction","abstract_introduction"),("Methods","abstract_methods"),("Results","abstract_results"),("Conclusion","abstract_conclusion"))
    if available("abstract") or fields.any(x=>has(g(x.at(1)))){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract")}
      for (lab,k) in fields{if has(g(k)){block(width:100%,[#strong(lab+":") #g(k)])}}
      keys()
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let defer(f,marker:false)=context{
    let parts=oni-parts(f)
    if parts==none{return f}
    if marker{block(width:100%,above:12pt,below:12pt,align(center,[[#f.supplement #numbering(f.numbering,fnum(f)) about here#if f.kind==image{[ — export artwork using Separate figures]}]]))}
    [#metadata((kind:f.kind,n:numbering(f.numbering,fnum(f)),body:parts.body,title:parts.title,translated:parts.translated,note:parts.note,footnotes:parts.footnotes,supplement:f.supplement))<deferred-display>]
  }
  let deferred(k,titles:false,artwork:false,index:0,break-first:true)=context{
    let all=query(<deferred-display>).map(x=>x.value).filter(x=>x.kind==k)
    let items=if index>0{all.slice(calc.min(index - 1,all.len()),calc.min(index,all.len()))}else{all}
    for (i,item) in items.enumerate(){
      if (i==0 and break-first) or (i>0 and not titles){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      if item.title!=none and not artwork and (k!=image or titles){
        block(width:100%,above:0pt,below:7pt,sticky:true,align(left,[#item.supplement #item.n]))
        block(width:100%,below:7pt,sticky:true,align(left,emph(item.title)))
      }
      if not titles {
        if k==table{set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);align(center,item.body)}else{align(center,item.body)}
        if k==image and item.title!=none and not artwork{block(width:100%,above:7pt,[#emph[#item.supplement #item.n.] #item.title])}
        if item.note!=none{block(above:5pt,text(size:10pt,item.note))}
        if item.footnotes!=none{item.footnotes}
      }
      if item.translated!=none and not artwork{block(item.translated)}
    }
  }
  let defer-table(t,marker:false)={
    if marker{block(width:100%,above:12pt,below:12pt,align(center,[[Table about here]]))}
    [#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table]))<deferred-display>]
  }
  let remove-text-notes(x)=if has(x){if x.has("children"){x.children.filter(z=>z.func()!=footnote).join()}else if x.func()!=footnote{x}}
  let appendix(export:false)=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>if not export{
          block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([Appendix#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        flow(if export{remove-text-notes(pieces.slice(start,stop).join())}else{pieces.slice(start,stop).join()})
      }
    }
  }
  let record-only()={
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      show text:_=>[]
      show selector(raw).or(quote).or(line).or(rect):none
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:_=>[]
      show footnote.entry:_=>[]
      show ref:_=>[]
      show figure.where(kind:image):defer
      show figure.where(kind:table):defer
      show table:t=>defer-table(t)
      pdf.artifact({
        remove-text-notes(s("body"))
        remove-text-notes(s("tables"))
        remove-text-notes(s("figures"))
        appendix(export:true)
      })
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()}}
  else if mode=="appendix"{title();appendix();if available("appendix"){refs()}}
  else if mode=="figures"{
    record-only()
    deferred(image,break-first:false)
  }
  else{
    if named and mode=="complete"{titlepage();pagebreak(weak:true);title()}
    else{title();author-block();if named{sect("Funding statement","funding");sect("Conflict of interest","conflicts")}}
    abs()
    if mode=="formatted"{
      {
        show figure.where(kind:image):set figure(alt:"Figure supplied separately")
        show figure.where(kind:table):set figure(alt:"See table after the references")
        show figure.where(kind:image):f=>defer(f,marker:true)
        show figure.where(kind:table):f=>defer(f,marker:true)
        show table:t=>defer-table(t)
        flow(s("body"))
        s("tables")
        s("figures")
      }
      if named and mode!="complete"{
        sect("Acknowledgments","acknowledgements")
        sect("Author note","author-note")
        for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Permissions","permissions"),("Author contributions","author-contributions"),("AI use declaration","ai-declaration")){sect(label,k)}
      }
      refs()
      deferred(table)
      deferred(image,titles:true)
      context if query(<deferred-display>).any(x=>x.value.kind==image){notice([Figure artwork is not included in this formatted manuscript.])}
    }else{
      flow(s("body"))
      s("tables")
      s("figures")
      if named and mode!="complete"{
        sect("Acknowledgments","acknowledgements")
        sect("Author note","author-note")
        for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Permissions","permissions"),("Author contributions","author-contributions"),("AI use declaration","ai-declaration")){sect(label,k)}
      }
      refs()
    }
    if mode=="complete"{
      if available("appendix"){pagebreak(weak:true);appendix()}
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("appendix"){notice([Appendix material is not included here.])}
      if available("supplement"){notice([Supplementary material is not included here.])}
    }
  }
}
