#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:4pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,strong(t))}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let identity(details:true)={
    if not named{return}
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      if has(aff(a)){block(aff(a))}
      for (label,value) in (("E-mail",a.at("email",default:"")),("Telephone",a.at("phone",default:"")),("Address",a.at("address",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:"")),("Location",a.at("location",default:""))){
        if has(value){block([#label: #value])}
      }
      if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author])}
    }
    if details{sect("Author note","author-note")}
  }
  let front()={
    let typ=(research:"Research article",review:"Review essay",viewpoint:"Planning viewpoint").at(g("article_type",d:"research"))
    block(typ)
    title-block()
    if named and authors.len()>0{block(width:100%,sticky:true,authors.map(a=>a.name).join(", "));let units=authors.map(aff).filter(has).dedup();if units.len()>0{block(units.join("; "))}}
    if available("abstract") or available("takeaway-for-practice") or available("body"){
      heading(numbering:none)[Abstract]
      block(width:100%,above:4pt,[#strong[Problem, research strategy, and findings:] #s("abstract")])
      block(width:100%,above:4pt,[#strong[Takeaway for practice:] #s("takeaway-for-practice")])
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[Keywords: #meta.keywords_list.join("; ")])}
    if named and available("biography"){sect("About the author(s)","biography")}
  }
  let declarations()={
    if named{sect("Acknowledgments","acknowledgements");sect("Funding","funding");sect("Author note","author-note")}
    heading(numbering:none)[Disclosure statement]
    let key=if named{"conflicts"}else{"conflicts-blind"}
    if available(key){s(key);parbreak()}
    for (label,k) in (("Ethics","ethics"),("Data availability statement","data-availability")){sect(label,if named{k}else{k+"-blind"})}
  }
  let body-with-ai()={
    let b=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if not available(key){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let method=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if method==none{none}else{range(method+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)}
    if stop==none{bits.join();heading(level:if method==none{1}else{2},numbering:none)[Use of generative AI];s(key);parbreak()}
    else{bits.slice(0,stop).join();heading(level:2,numbering:none)[Use of generative AI];s(key);parbreak();bits.slice(stop).join()}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    pagebreak(weak:true)
    let b=s("appendix")
    let bits=b.at("children",default:(b,))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];b}
    else{
      for i in range(cuts.len()){
        if i>0{pagebreak(weak:true)}
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let note-counter=counter("japa-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    note-counter.step()
    context{
      let n=note-counter.get().first()
      [#metadata((n:n,body:f.body))<japa-endnote>#link(label("japa-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context{
    let items=query(<japa-endnote>).map(m=>m.value)
    if items.len()>0 or available("endnotes"){
      heading(numbering:none)[Endnotes]
      for e in items{block(width:100%,[#metadata(none)#label("japa-"+str(e.n))#super(str(e.n)) #e.body])}
      if available("endnotes"){s("endnotes")}
    }
  }
  let capture(body)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<japa-art>])
        block(width:100%,above:6pt,below:6pt,[\[#number-text(f.supplement) #n about here\]])
      }else{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<japa-art>])}
    body
  }
  let display-content()={oni-run-in-headings(body-with-ai(),levels:(4,5));s("tables");s("figures")}
  let deferred(kind)=context{
    let entries=query(<japa-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for r in entries{
      pagebreak(weak:true)
      let cap=if r.n!=none{block(width:100%,sticky:kind==table,[#strong[#r.supplement #r.n] #if r.title!=none{r.title}])}
      if kind==table{cap;r.body}
      else{oni-figure(r.body,kind:image,caption:none);cap}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      r.footnotes
    }
  }
  if mode=="bio"{title-block(t:[Author Bio]);title-block();identity();if named{sect("About the author(s)","biography")}}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();identity(details:false);if named{s("cover-letter")}}
  else if mode=="supplement"{title-block(t:[Supplementary material]);title-block();identity(details:false);s("supplement");notes();refs()}
  else{
    front()
    capture(display-content())
    declarations()
    notes()
    refs()
    capture(appendix())
    deferred(table)
    deferred(image)
    if mode=="complete"{sect("Supplementary material","supplement");if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement"){[Supplementary material is supplied separately.]}
      if named and available("cover-letter"){[The cover letter accompanies the manuscript separately.]}
    }
  }
}
