#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.75in,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","revised","complete","title","cover","response")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:false),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:(..n)=>{let v=n.pos();numbering(("I.","A.","1.").at(calc.min(v.len()-1,2)),v.last())})
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:14pt,weight:"regular")
  show heading.where(level:3):set text(size:12pt,weight:"regular")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(size:12pt,weight:"bold")
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:5):set text(size:12pt,style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:0pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:0pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:1.5pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("artwork","tables","captions")
  let notes()=if present("endnotes"){block(width:100%,s("endnotes"))}
  show footnote.entry:e=>context{if not query(<export-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let image-description(c)={if c==none{return ()};if c.func()==image{return (c.at("alt",default:none),)};let kids=c.at("children",default:());if c.has("body"){kids.push(c.body)};kids.map(image-description).flatten()}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p);if p.kind==image{let alts=image-description(p.body).filter(has).filter(v=>v!=number-text(p.title));block(width:100%,above:3pt,[Alt text: #if alts.len()>0{alts.join("; ")}else{[Description not supplied.]}])}}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,text(size:14pt,weight:"bold",t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none)[Bibliography]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let details(a)={
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let info=units+("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      info
    }
    if people.len()>0{
      block(width:100%,align(left,people.enumerate().map(((i,a))=>[#a.name#if details(a).len()>0{footnote(numbering:_=>"*"*(i+1),details(a).join("; "))}#if a.at("corresponding",default:false){[ (Corresponding author)]}]).join([ and ])))
      counter(footnote).update(0)
    }
    section("Contact details","contact-details");section("Present address","present-address")
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(numbering:"A.1")
    show figure.where(kind:image):set figure(numbering:n=>"A."+str(n))
    show figure.where(kind:table):set figure(numbering:n=>"A."+str(n))
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    a
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[\[insert - Table #n. #if p!=none{p.title}else if f.caption!=none{f.caption.body} - here\]])}
          else{block(width:100%,above:6pt,below:6pt,[\[insert - Figure #n. #if p!=none{p.title}else if f.caption!=none{f.caption.body} - here\] #linebreak()Alt text: #if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{[Description not supplied.]}])}

        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table supplied separately.]))}])
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0 and mode!="captions"{pagebreak(weak:true);heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#if kind==table{[Table ]}else{[Figure ]}#str(r.n). #if r.title!=none{r.title}])}
      if captions-only{caption;if kind==image{let alts=r.alt-values.filter(has);block([Alt text: #if alts.len()>0{alts.join("; ")}else{[Description not supplied.]}])}}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:[Figure],numbering:_=>r.n,alt:if has(r.alt){r.alt}else{number-text(r.supplement)+" "+if r.n==none{""}else{str(r.n)}})
          show figure.where(kind:image):set figure(supplement:[Figure])
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let main-text()={s("body");s("figures");s("tables");appendix()}
  let title-block()=title()
  let thanks(ack,ai)=if present(ack) or present(ai){heading(numbering:none)[Acknowledgements];s(ack);if present(ack) and present(ai){parbreak()};if present(ai){[AI disclosure: #s(ai)]};parbreak()}
  let coi()=if named{section("Competing interests","conflicts")}else{section("Competing interests","conflicts-blind")}
  let captions()={deferred(image,captions-only:true);section("Additional figure captions","figure-legends")}
  if mode in ("artwork","captions","tables"){
    title(t:if mode=="tables"{[Tables]}else if mode=="captions"{[Figure captions]}else{[Illustrations]})
    capture(main-text(),source-only:true,tables:mode in ("tables","captions"),images:mode!="tables")
    if mode=="tables"{deferred(table);section("Table notes","table-legends")}
    else if mode=="captions"{captions();deferred(table,captions-only:true);section("Table notes","table-legends");if not meta.is_blind{section("Permissions","permissions")}}
    else{deferred(image,artwork:true)}
  }else if mode=="abstract"{title();abstract()}
  else if mode=="title"{
    title-block();identity();section("Key Points","key-points");if has(g("word_count")){block([Word count: #g("word_count")])};coi();if named{section("Ethical approval","ethics");section("Consent","consent");section("Data availability","data-availability");section("Author contributions","author-contributions");section("AI disclosure","ai-use");section("Permissions","permissions")}
    if named{
      section("Acknowledgements","acknowledgements");section("Funding","funding")
      section("Author biography","biography")
    }
  }
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");if present("supplement") and present("supplementary"){parbreak()};s("supplementary");section("Transcripts","transcripts");notes()}
  else if mode=="cover"{if named{title();identity();section("Cover letter","cover-letter");section("AI disclosure","ai-use")}}
  else if mode=="response"{if named{section("Response to reviewers","reviewer-response")}}
  else{
    title-block()
    if named{identity();if mode=="complete"{section("Author biography","biography")}}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    section("Key Points","key-points")
    if present("abstract"){if mode=="complete"{section("Abstract","abstract")}else{notice("The abstract is supplied separately; Key Points form the manuscript summary.","摘要另交；主稿使用Key Points。","摘要另交；主稿使用Key Points。")}}
    main-text()
    section("Multimedia excerpts","multimedia")
    if named and mode=="complete"{thanks("acknowledgements","ai-use");coi();section("Funding","funding");section("Author contributions","author-contributions");section("Ethical approval","ethics");section("Consent","consent");section("Data availability","data-availability")}
    else if named{thanks("acknowledgements","ai-use");coi();section("Funding","funding");section("Ethical approval","ethics");section("Consent","consent");section("Data availability","data-availability");section("Author contributions","author-contributions")}
    else{thanks("acknowledgements-blind","ai-use-blind");coi();section("Funding","funding-blind");section("Ethical approval","ethics-blind");section("Consent","consent-blind");section("Data availability","data-availability-blind")}
    if mode=="complete"{section("Supplementary material","supplement");s("supplementary");parbreak();section("Transcripts","transcripts");if named{section("Cover letter","cover-letter");section("Response to reviewers","reviewer-response")}}
    else if present("supplement") or present("supplementary") or present("transcripts"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
    notes()
    if present("bib_manual"){section("References supplied by author","bib_manual")}
    section("Figure captions","figure-legends")
    section("Table notes","table-legends")
    if mode=="complete" and named{section("Permissions","permissions")}
  }
}
