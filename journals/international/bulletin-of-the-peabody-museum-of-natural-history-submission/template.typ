#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","contacts","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,sticky:true,text(size:14pt,meta.title))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(x)=block(width:100%,above:6pt,below:6pt,x)
  let ident(contacts:false)=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,a.name)
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      if a.at("corresponding",default:false){block([Corresponding author: #a.at("email",default:"")])}
      if contacts{
        for (lab,x) in (("Position",a.at("position",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){if has(x){block([#lab: #x])}}
      }
    }
    if contacts{
      sect("Additional author information","author-information")
      sect("Contact details","contact-details")
    }
  }
  let abstract()={
    let keys=("abstract","abstract-objective","abstract-objectives","abstract-background","abstract-method","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
    if keys.any(available){heading(numbering:none)[Abstract];keys.filter(available).map(s).join([ ]);parbreak()}
    sect("Abstract in another language","abstract-alt")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[Literature Cited]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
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
  show footnote.entry:e=>context{if not query(<peabody-inlined-note>).any(m=>m.value==e.note.location()) and not query(<peabody-source-note>).any(m=>m.value==e.note.location()) and not query(<peabody-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let inline-notes(body)={
    show footnote:f=>context{[#metadata(f.location())<peabody-inlined-note> (#f.body)]}
    body
  }
  let table-body(body)=context{
    let owner=here()
    let tc=counter("peabody-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<peabody-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<peabody-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }

  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let legend=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and (legend==none or a!=number-text(legend))).dedup()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,caption:legend,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if descriptions.len()>0{descriptions.join("; ")}else{none}))<peabody-art>])
        if not source-only{notice(if mode=="complete"{[#f.supplement #n follows the manuscript.]}else{[#f.supplement #n is supplied separately.]})}
      }else if not source-only{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<peabody-art>#if not source-only{notice(if mode=="complete"{[Uncaptioned table follows the manuscript.]}else{[Uncaptioned table is supplied separately.]})}])
    if source-only{
      set figure(alt:"Source element")
      show text:none
      show image:none
      show raw:none
      show line:none
      set heading(bookmarked:false)
      show heading:none
      show quote:q=>q.body
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<peabody-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      body
    }else{inline-notes(body)}
  }
  let art(kind,captions:false)=context{
    let items=query(<peabody-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if not captions and i>0{pagebreak(weak:true)}
      if captions{
        block(width:100%,above:12pt,below:12pt,{
          set par(first-line-indent:0pt)
          if x.n!=none{[#if kind==table{[Table]}else{[Figure]} #x.n. ]}
          inline-notes(x.caption)
          if x.translated!=none{[ #inline-notes(x.translated)]}
          if x.note!=none{[ #inline-notes(x.note)]}
          if x.footnotes!=none{[ #inline-notes(x.footnotes)]}
        })
      }else if kind==table{
        if x.n!=none{block(width:100%,sticky:true,[Table #x.n])}
        table-body(x.body)
      }else{
        if x.n!=none{block(width:100%,sticky:true,[Figure #x.n])}
        figure(x.body,kind:image,numbering:none,alt:if x.alt!=none{x.alt}else if x.caption!=none{number-text(x.caption)}else{none})
      }
    }
  }
  let supplemental()=if available("supplement"){
    heading(numbering:none)[Supplementary material]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    show:oni-figures.with(layout:p=>if p.kind==table{
      p.words
      if p.above{p.captions;v(4pt,weak:true)}
      table-body(p.body)
      if not p.above{v(4pt,weak:true);p.captions}
      if p.note!=none{block(p.note)}
      p.footnotes
    }else{oni-figure-layout(p)})
    show block:b=>if b.at("width",default:auto)==100% and b.body!=none and b.body.func()==table{table-body(b)}else{b}
    inline-notes(s("supplement"))
  }
  let body()={s("body");s("tables");s("figures");appendix()}
  let private-info()=if named{
    for (t,k) in (("Funding","funding"),("Conflict of interest","conflicts"),("Ethics","ethics"),("Data availability","data-availability"),("Author contributions","author-contributions"),("Permissions","permissions"),("AI use disclosure","ai-declaration")){sect(t,k)}
  }
  if mode=="contacts"{title();ident(contacts:true);private-info()}
  else if mode=="cover"{if named{title();ident(contacts:true);sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();supplemental()}
  else if mode=="references"{refs()}
  else if mode=="tables"{capture(body(),source-only:true);art(table)}
  else if mode=="figures"{capture(body(),source-only:true);art(image)}
  else if mode=="captions"{capture(body(),source-only:true);art(table,captions:true);art(image,captions:true);sect("Additional figure captions","figure-legends")}
  else{
    title();ident(contacts:mode=="complete");abstract()
    capture({s("body");s("tables");s("figures")})
    if named{sect("Acknowledgments","acknowledgements");private-info()}
    else{for (t,k) in (("Ethics","ethics-blind"),("Data availability","data-availability-blind"),("AI use disclosure","ai-declaration-blind")){sect(t,k)}}
    sect("Notes","notes")
    capture(appendix())
    refs()
    context if query(<peabody-art>).len()>0{notice(if mode=="complete"{[Table and figure captions and artwork follow the manuscript.]}else{[Tables, figures, and captions are supplied separately.]})}
    if mode=="complete"{
      pagebreak(weak:true);art(table,captions:true);art(image,captions:true);sect("Additional figure captions","figure-legends")
      art(table);art(image);supplemental()
      if named{sect("Cover letter","cover-letter")}
    }else{
      if available("figure-legends"){notice([Additional captions are supplied separately.])}
      if available("supplement"){notice([Supplementary material is supplied separately.])}
      if named and (available("contact-details") or available("author-information") or authors.any(a=>has(a.at("address",default:"")) or has(a.at("phone",default:"")) or (not a.at("corresponding",default:false) and has(a.at("email",default:""))))){notice([Additional author details accompany the submission.])}
      if named and available("cover-letter"){notice([The cover letter accompanies the submission.])}
    }
  }
}
