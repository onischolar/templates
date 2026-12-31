#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:0pt,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","revised","complete","title","cover","response")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:15.6pt,separator:none)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("artwork","tables","captions")
  let notes-counter=counter("submission-endnotes")
  show footnote:f=>if f.numbering!="1"{f}else{context{
    notes-counter.step()
    context{let n=notes-counter.get().first();[#super(str(n))#metadata((n:n,body:f.body))<submission-note>]}
  }}
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let notes()=context{
    let entries=query(<submission-note>).map(v=>v.value)
    let preface=if named{"notes-preface"}else{"notes-preface-blind"}
    let accepted=named and mode in ("manuscript","revised","complete")
    if entries.len()>0 or present("endnotes") or present(preface) or (accepted and (present("acknowledgements") or present("funding"))){
      pagebreak(weak:true);heading(numbering:none,if entries.len()==1 and not present("endnotes") and not present(preface) and not (accepted and (present("acknowledgements") or present("funding"))){[Note]}else{[Notes]})
      if accepted and present("acknowledgements"){block(width:100%,below:lead,s("acknowledgements"))}
      if accepted and present("funding"){block(width:100%,below:lead,s("funding"))}
      if present(preface){block(width:100%,below:lead,s(preface))}
      for e in entries{block(width:100%,above:lead,below:lead,[#str(e.n). #e.body])}
      s("endnotes")
    }
  }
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
    }else{oni-figure-layout(p);if p.kind==image{let alts=image-description(p.body).filter(has).filter(v=>v!=number-text(p.title));block(width:100%,above:3pt,[#text("<alt text>") #if alts.len()>0{alts.join("; ")}else{[Description not supplied.]}])}}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,t))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,if slots.bib_entries.len()==1 and not present("bib_manual"){[Work Cited]}else{[Works Cited]})
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){
    let ap=s("appendix");let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=str(i+1)
      counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:"Appendix")
        show heading.where(level:1):h=>block(width:100%,sticky:true,[Appendix #letter. #h.body])
        show figure.where(kind:image):set figure(numbering:n=>numbering("1.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("1.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("1.1",i+1,n))])
        if starts.len()==0{heading(level:1)[Additional material]}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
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
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(alt:none):set figure(alt:"Description not supplied.")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:if f.kind==table{(f.at("alt",default:none),).filter(v=>has(v) and v!="Description not supplied." and v!=number-text(if p==none{if f.caption==none{[]}else{f.caption.body}}else{p.title}))}else{descriptions}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(left,text("<Table "+str(n)+">")))}
          else{block(width:100%,above:6pt,below:6pt,align(left,text("<Figure "+str(n)+">")))}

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
      if captions-only{caption;if kind==image{let alts=r.alt-values.filter(has);block([#text("<alt text>") #if alts.len()>0{alts.join("; ")}else{[Description not supplied.]}])}}else if kind==table{caption;let alts=r.alt-values.filter(has);block([#text("<alt text>") #if alts.len()>0{alts.join("; ")}else{[Description not supplied.]}]);table-body(r.body)}else if artwork{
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
  let main-text()={s("body");s("figures");s("tables");if mode in ("complete","appendix","artwork","tables","captions"){appendix()}else if present("appendix"){
      let ap=s("appendix")
      let ns=ap.at("children",default:(ap,)).filter(x=>x.func()==heading and x.at("depth",default:1)==1).len()
      for i in range(calc.max(1,ns)){notice("<Appendix "+str(i+1)+">","附录 "+str(i+1)+" 另交。","附錄 "+str(i+1)+" 另交。")}
    }}
  let title-block()={title();if has(g("word_count")){block([Word count: #g("word_count")])}}
  let coi()=if named{section("Competing interests","conflicts")}else{section("Competing interests","conflicts-blind")}
  let captions()={deferred(image,captions-only:true);section("Additional figure captions","figure-legends")}
  if mode in ("artwork","captions","tables"){
    title(t:if mode=="tables"{[Tables]}else if mode=="captions"{[Figure captions]}else{[Illustrations]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table);section("Table notes","table-legends")}
    else if mode=="captions"{captions();if not meta.is_blind{section("Permissions","permissions")}}
    else{deferred(image,artwork:true)}
  }else if mode=="appendix"{appendix();notes()}else if mode=="abstract"{title();abstract()}
  else if mode=="title"{
    title-block();identity();coi()
    if named{
      section("Acknowledgements","acknowledgements");section("Funding","funding")
      section("Author biography","biography")
    }
  }
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");s("supplementary");section("Transcripts","transcripts");notes()}
  else if mode=="cover"{if named{section("Cover letter","cover-letter")}}
  else if mode=="response"{if named{section("Response to reviewers","reviewer-response")}}
  else{
    title-block()
    if named and (people.len()>0 or present("biography")){identity();if mode in ("complete","revised"){section("Author biography","biography")}else if present("biography"){notice("Author biography is supplied separately after acceptance.","作者简介在接收后另交。","作者簡介在接收後另交。")};if present("body") or present("abstract"){pagebreak(weak:true);title()}}
    abstract()
    if mode=="complete"{
      show figure.where(kind:table):f=>{
        f
        let a=f.at("alt",default:none)
        let cap=if f.caption==none{[]}else{f.caption.body}
        block(width:100%,above:3pt,[#text("<alt text>") #if has(a) and a!=number-text(cap){a}else{[Description not supplied.]}])
      }
      main-text()
    }else{capture(main-text(),tables:true)}
    section("Multimedia excerpts","multimedia")
    if named{coi();section("AI disclosure","ai-use")}
    else{coi();section("AI disclosure","ai-use-blind")}
    if mode=="complete"{section("Supplementary material","supplement");s("supplementary");section("Transcripts","transcripts");if named{section("Cover letter","cover-letter");section("Response to reviewers","reviewer-response")}}
    else if present("supplement") or present("supplementary") or present("transcripts"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
    notes()
    refs()
    if mode=="complete"{section("Figure captions","figure-legends")}else if present("figure-legends"){notice("Figure captions accompany the original illustrations.","图题随独立插图另交。","圖題隨獨立插圖另交。")}
    section("Table notes","table-legends")
    if mode=="complete" and named{section("Permissions","permissions")}
  }
}
