#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","revised","complete","title","cover","response","biography","accepted")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1.25in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=8.7pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:false),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:41.4pt,below:0pt,sticky:true)
  show heading.where(level:2):set block(above:20.7pt,below:0pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:lead)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("artwork","tables","captions")
  show footnote.entry:e=>context{if mode not in ("artwork","tables","captions","accepted","accepted-notes") and not query(<submission-source-footnote>).any(x=>x.value==e.note.location()) and not query(<export-table-note>).any(x=>x.value.loc==e.note.location()){e}}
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
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,t))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none)[References]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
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
    if present("abstract"){heading(numbering:none)[Abstract];{set text(lang:"en");s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){ context {
    let save-h=counter(heading).get()
    let save-i=counter(figure.where(kind:image)).get()
    let save-t=counter(figure.where(kind:table)).get()
    let save-e=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c;parbreak()
    counter(heading).update(save-h)
    counter(figure.where(kind:image)).update(save-i)
    counter(figure.where(kind:table)).update(save-t)
    counter(math.equation).update(save-e)
  }}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure") if images or source-only
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n about here\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(left,[(fig. #n here)]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table follows the references.]))}])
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
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#r.supplement #r.n. #if r.title!=none{r.title}])}
      if captions-only{caption;if kind==image{let alts=r.alt-values.filter(has);if alts.len()>0{block([Alt text: #alts.join("; ")])}}}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{number-text(r.supplement)+" "+if r.n==none{""}else{str(r.n)}})
          show figure.where(kind:image):set figure(supplement:r.supplement)
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if not (kind==image and artwork and mode in ("manuscript","complete")){if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)};if r.footnotes!=none{r.footnotes}}
    }
  }
  let main-text()={
    s("body");s("figures");s("tables");appendix()
  }
  let title-block()={title();if has(g("word_count")){block([Word count: #g("word_count")])}}
  let coi()=if named{if present("conflicts"){section("Competing interests","conflicts")}else if g("no_competing_interests",d:false){heading(numbering:none)[Competing interests];block([The author(s) declare none.])}}else{section("Competing interests","conflicts-blind")}
  let captions()={deferred(image,captions-only:true);section("Additional figure captions","figure-legends")}
  if mode in ("artwork","captions","tables"){
    title(t:if mode=="tables"{[Tables]}else if mode=="captions"{[Illustration captions]}else{[Illustrations]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table);section("Table notes","table-legends")}
    else if mode=="captions"{captions();if not meta.is_blind{section("Permissions","permissions")}}
    else{deferred(image,artwork:true);section("Additional illustration captions","figure-legends")}
  }else if mode=="title"{title-block();identity();abstract();if named{section("Acknowledgements","acknowledgements");section("Funding","funding");coi()}}
  else if mode=="biography"{title();if named{identity();section("Biographical note","biography")}}
  else if mode=="english-summary"{title();section("English summary","summary-en")}
  else if mode=="appendices"{appendix()}
  else if mode=="accepted-notes"{
    title(t:[Notes])
    {
      set heading(outlined:false,bookmarked:false)
      show figure.where(kind:image):set figure(alt:"Figure")
      show figure.where(kind:table):set figure(alt:"Table")
      set math.equation(alt:"Equation")
      show selector(text).or(raw,math.equation,ref,parbreak,line,figure,table,image,pagebreak):none
      show list:l=>pdf.artifact(l.children.map(it=>it.body).join())
      show enum:l=>pdf.artifact(l.children.map(it=>it.body).join())
      show heading:h=>h.body
      show footnote:f=>context{counter("oh-note").step();context{pdf.artifact([#metadata((n:counter("oh-note").get().first(),body:f.body))<oh-note>])}}
      s("body");s("endnotes")
    }
    context{for v in query(<oh-note>){block(width:100%,above:lead,[#v.value.n. #v.value.body])}}
    section("Additional notes","endnotes")
  }
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");s("supplementary")}
  else if mode=="cover"{if named{title();identity();section("Cover letter","cover-letter");section("Acknowledgements","acknowledgements");coi();section("Related manuscripts and explanation of differences","related-works");section("AI disclosure","ai-use")}}
  else if mode=="response"{if named{section("Response to reviewers","reviewer-response")}}
  else{
    title();if has(g("word_count")){block([Word count: #g("word_count")])}
    if named{identity()}
    if mode=="complete"{abstract();section("English summary","summary-en")}else if present("abstract") or meta.keywords_list.len()>0{notice("Abstract and keywords accompany the title page.","摘要及关键词随题页另交。","摘要及關鍵詞隨題頁另交。")}
    if mode=="complete"{main-text()}
    else if mode=="accepted"{
      {show footnote:f=>context{counter("oh-note").step();context{super(str(counter("oh-note").get().first()))}};capture({s("body");s("figures");s("tables")},tables:false,images:true)}
      if present("appendix"){notice("Appendices accompany the separate accepted file.","接收稿附录另交。","接收稿附錄另交。")}
      notice("The numbered notes accompany the separate accepted notes file.","编号尾注随接收稿尾注文件另交。","編號尾註隨接收稿尾註文件另交。")
    }else{capture(main-text(),tables:false,images:true)}
    if named{section("Acknowledgements","acknowledgements");section("Funding","funding");coi();section("AI disclosure","ai-use")}
    else{section("Acknowledgements","acknowledgements-blind");section("Funding","funding-blind");coi();section("AI disclosure","ai-use-blind")}
    section("Abbreviations","abbreviations")
    if mode=="complete"{refs()}else if present("bib_manual"){section("References supplied by author","bib_manual")};if mode!="accepted"{section("Endnotes supplied by author","endnotes")}
    if mode=="revised"{deferred(image,captions-only:true)};context{if mode!="complete" and query(<submission-art>).len()>0{notice("Illustrations and captions accompany separate files.","插图及图题随独立文件另交。","插圖及圖題隨獨立文件另交。")}};if mode!="complete" and present("summary-en"){notice("The English summary accompanies the separate file.","英文长摘要另交。","英文長摘要另交。")}
    section("Table notes","table-legends");if mode=="complete"{section("Figure captions","figure-legends")}else if present("figure-legends"){notice("The additional illustration captions accompany the separate PDF.","补充图题随独立图集另交。","補充圖題隨獨立圖集另交。")}
    if named and mode=="complete"{section("Author positions","author-positions");if has(g("running_title")){block([Running head: #g("running_title")])};section("Author biography","biography");section("Related manuscripts and explanation of differences","related-works")}
    else if named and present("biography"){notice("Author biography accompanies the separate biographical note file.","作者简介随题页另交。","作者簡介隨題頁另交。")}
    if mode=="complete" and not meta.is_blind{section("Permissions","permissions")}
    if mode=="complete"{section("Supplementary material","supplement");s("supplementary");if named{section("Cover letter","cover-letter");section("Response to reviewers","reviewer-response")}}
    else if present("supplement") or present("supplementary"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
  }
}
