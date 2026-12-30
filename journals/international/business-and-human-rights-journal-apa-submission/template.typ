#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==2{numbering("A.",n.pos().last())}else{[]})
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set heading(numbering:none)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:3):set block(below:0pt)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title(star:false)=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong([#meta.title#if star{super("*")}])))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if a.at("corresponding",default:false){block([Corresponding author])}
      for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){if has(v){block([#label: #v])}}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
  }
  let declarations()={
    let suffix=if named{""}else{"-blind"}
    for (lab,k) in (("Ethics approval","ethics"),("Competing interests","conflicts"),("Data availability","data-availability"),("AI use disclosure","ai-declaration")){sect(lab,k+suffix)}
    if named{
      for (lab,k) in (("Author note","author-note"),("Present address details","present-address"),("Acknowledgements","acknowledgements"),("Financial support","funding"),("Permissions","permissions"),("Author contributions","author-contributions")){sect(lab,k)}
    }
  }
  let titlepage()={
    title();author-block()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    declarations()
  }
  let abs()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.sorted(key:k=>lower(k)).join("; ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<smh-table-note>).any(m=>m.value.origin==e.note.location()){e}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n about here — table appears after the references.]))}
        else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n about here — figure appears after the references.]))}
      }else{f}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>
      #block(width:100%,above:6pt,below:6pt,align(center,[Table appears after the references.]))
    ])
    body
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or kind==image or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:8pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:8pt,sticky:true,r.title)}
      }
      if kind==table{
        let note-counter=counter("smh-table-note")
        note-counter.update(0)
        {
          show footnote:f=>context{
            note-counter.step()
            context{let n=note-counter.get().first();[#metadata((table:i,index:n,body:f.body,origin:f.location()))<smh-table-note>#super(numbering("a",n))]}
          }
          block(width:100%,breakable:true,r.body)
        }
        context{for n in query(<smh-table-note>).map(x=>x.value).filter(n=>n.table==i){block(width:100%,[#super(numbering("a",n.index)) #n.body])}}
      }else{align(center,r.body)}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let remove-text-notes(x)=if has(x){if x.has("children"){x.children.filter(z=>z.func()!=footnote).join()}else if x.func()!=footnote{x}}
  let appendix(export:false)=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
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
          block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        flow(pieces.slice(start,stop).join())
      }
    }
  }
  let body-flow()={
    let b=s("body")
    let ai=if named{"ai-methods"}else{"ai-methods-blind"}
    let pieces=if has(b){b.at("children",default:(b,))}else{()}
    let i=pieces.position(p=>p.func()==heading and p.at("depth",default:1)==1 and p.body in ([Method],[Methods],[Methodology],[Materials and Methods],[Research Methods]))
    if not available(ai){flow(b)}
    else if i==none{flow(b);sect("AI use in research",ai)}
    else{flow(pieces.slice(0,i+1).join());heading(level:2,numbering:none)[AI use in research];s(ai);flow(pieces.slice(i+1).join())}
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{titlepage();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{block(width:100%,sticky:true,align(center,strong([Supporting information])));title();if available("supplement"){s("supplement")}else{s("body")}}
  else{
    title()
    if named{author-block()}
    abs()
    capture({body-flow();s("tables");s("figures")})
    declarations()
    refs()
    appendix()
    deferred(table)
    deferred(image)
    if available("figure-legends"){sect("Figure legends","figure-legends")}
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supporting information","supplement")}
      if named{sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supporting information is supplied separately.])}
      if named and available("cover-letter"){notice([The cover letter is supplied separately.])}
    }
  }
}
