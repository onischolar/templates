#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","complete","cover")
  let authors=if named{meta.authors}else{()}
  let selected=str(g("supplementary_tables")).split(regex("[,;[:space:]]+")).filter(x=>x.match(regex("^[0-9]+$"))!=none).map(int).filter(x=>x>0).dedup().sorted()
  let table-number(n)=if n in selected{"S"+str(selected.position(x=>x==n)+1)}else{str(n - selected.filter(x=>x < n).len())}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right,header:context{set text(size:12pt);[#g("running_head")#h(1fr)#counter(page).display("1")]})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show figure.where(kind:table):set figure(numbering:table-number)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set text(font:("Arial",)+latin-sans,size:10pt,top-edge:1em,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:("Arial",)+latin-sans,size:10pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(x)=block(width:100%,above:6pt,below:6pt,align(center,x))
  let titlepage()={
    set par(first-line-indent:0pt)
    v(2in)
    title()
    if has(g("submission_date")){align(center,block(g("submission_date")))}
    if named{
      for a in authors{
        block(width:100%,sticky:true,strong(a.name))
        let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
        if units.len()>0{block(units.join("; "))}
        for (lab,x) in (("Current position",a.at("position",default:"")),("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
        if a.at("corresponding",default:false){block([Corresponding author])}
      }
      for (lab,k) in (("Author information","author-information"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Conflicts of interest","conflicts"),("Ethics disclosures","ethics"),("Data availability","data-availability"),("Author contributions","author-contributions"),("Permissions","permissions"),("AI use disclosure","ai-declaration")){sect(lab,k)}
    }
  }
  let paragraph-content(x)=if has(x){x.at("children",default:(x,)).map(y=>if y.func()==parbreak{[ ]}else{y}).join()}
  let abstract()={
    let groups=(("Objective",("abstract-objective","abstract-objectives","abstract-background")),("Method",("abstract-method","abstract-methods")),("Results",("abstract-results",)),("Conclusions",("abstract-conclusion","abstract-conclusions")))
    if available("abstract") or groups.any(x=>x.last().any(available)){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      let series=groups.map(x=>{
        let vals=x.last().filter(available).map(k=>paragraph-content(s(k)))
        if vals.len()>0{[#strong(emph(x.first())): #vals.join([ ])]}else{[]}
      }).filter(has)
      ((if available("abstract"){(paragraph-content(s("abstract")),)}else{()})+series).join([ ])
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    pagebreak(weak:true)
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      {
        counter(heading).update(0)
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        bits.slice(start,stop).join()
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<jsswr-inlined-note>).any(m=>m.value==e.note.location()) and not query(<jsswr-source-note>).any(m=>m.value==e.note.location()) and not query(<jsswr-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let inline-notes(body)={
    show footnote:f=>context{[#metadata(f.location())<jsswr-inlined-note> (#f.body)]}
    body
  }
  let table-body(body)=context{
    let owner=here()
    let tc=counter("jsswr-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jsswr-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<jsswr-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let legend=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and (legend==none or a.replace(regex("[[:space:]]+")," ")!=number-text(legend).replace(regex("[[:space:]]+")," "))).dedup()
        let seq=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let n=if f.numbering==none{none}else{numbering(f.numbering,seq)}
        let supplementary=f.kind==table and seq in selected
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,caption:legend,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if descriptions.len()>0{descriptions.join("; ")}else{none},supplementary:supplementary))<jsswr-art>])
        if not source-only{notice(if supplementary{[Table #n is supplied as supplemental online-only material.]}else{[\< Insert #f.supplement #n here \>]})}
      }else if not source-only{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none,supplementary:false))<jsswr-art>#if not source-only{notice([\< Insert uncaptioned table here \>])}])
    if source-only{
      set figure(alt:"Source element")
      show text:none
      show raw:none
      show image:none
      show line:none
      set heading(bookmarked:false)
      show heading:none
      show quote:q=>q.body
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jsswr-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      body
    }else{inline-notes(body)}
  }
  let art(kind,supplementary:false,all:false)=context{
    let items=query(<jsswr-art>).map(m=>m.value).filter(x=>x.kind==kind and (all or x.supplementary==supplementary))
    for (i,x) in items.enumerate(){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
      set text(font:("Arial",)+latin-sans,size:10pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      if x.n!=none{block(width:100%,sticky:true,strong(if kind==table{[Table #x.n]}else{[Figure #x.n]}))}
      if x.caption!=none{block(width:100%,sticky:true,emph(x.caption))}
      if kind==table{table-body(x.body)}else{
        figure(x.body,kind:image,numbering:none,alt:if x.alt!=none{x.alt}else if x.caption!=none{number-text(x.caption)}else{none})
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
      if kind==image{
        block([*Alt text:* #if x.alt!=none{x.alt}else{[Figure description not provided.] }])
      }
    }
  }
  let supplemental(with-heading:true)=if available("supplement"){
    if with-heading{heading(numbering:none)[Supplementary material]}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(selected.len())
    {
      show figure.where(kind:image):set figure(numbering:"S1")
      show figure.where(kind:table):set figure(numbering:"S1")
      show:oni-figures.with(layout:p=>if p.kind==table{
        p.words
        if p.above{p.captions;v(4pt,weak:true)}
        table-body(p.body)
        if not p.above{v(4pt,weak:true);p.captions}
        if p.note!=none{block(p.note)}
        p.footnotes
      }else{oni-figure-layout(p)})
      show block:b=>if b.at("width",default:auto)==100% and b.body!=none and b.body.func()==table{table-body(b)}else{b}
      show figure.where(kind:image):f=>context{
        set text(font:("Arial",)+latin-sans,size:10pt,top-edge:1em,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
        let p=oni-parts(f)
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(a=>has(a) and (p==none or p.title==none or a!=number-text(p.title))).dedup()
        f
        block([*Alt text:* #if descriptions.len()>0{descriptions.join("; ")}else{[Figure description not provided.]}])
      }
      inline-notes(s("supplement"))
    }
  }
  let body()={if available("body"){oni-run-in-headings(s("body"),levels:(4,5))};s("tables");s("figures")}
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{titlepage();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{
    capture({body();appendix()},source-only:true)
    title();heading(numbering:none)[Supplementary material]
    art(table,supplementary:true)
    supplemental(with-heading:false)
  }
  else if mode=="tables"{capture({body();appendix()},source-only:true);art(table,all:true)}
  else if mode=="figures"{capture({body();appendix()},source-only:true);art(image)}
  else if mode=="references"{refs()}
  else{
    titlepage()
    pagebreak(weak:true)
    abstract()
    if available("body"){pagebreak(weak:true);title()}
    capture(body())
    if not named{for (lab,k) in (("Ethics disclosures","ethics-blind"),("Data availability","data-availability-blind"),("AI use disclosure","ai-declaration-blind")){sect(lab,k)}}
    if available("notes"){sect("Additional information","notes")}
    refs()
    capture(appendix())
    art(table)
    art(image)
    sect("Additional figure legends","figure-legends")
    if mode=="complete"{
      if selected.len()>0{heading(numbering:none)[Supplementary material];art(table,supplementary:true);supplemental(with-heading:false)}else{supplemental()}
      if named{sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supplementary material is supplied separately.])}
      context if query(<jsswr-art>).any(x=>x.value.supplementary){notice([Supplemental online-only tables are supplied separately.])}
    }
  }
}
