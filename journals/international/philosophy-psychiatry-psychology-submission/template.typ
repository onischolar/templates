#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","revised","complete","title","cover","response")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1.25in,numbering:if mode=="title"{none}else{"1"},number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4):set text(style:"italic",weight:"bold")
  show heading.where(level:5):set text(style:"italic",weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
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
  set footnote.entry(gap:15.6pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("artwork","tables","captions")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("ppp-endnote").step()
    context{let n=counter("ppp-endnote").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ppp-note>]}
  }
  show footnote.entry:e=>context{if e.note.numbering!="1" and mode not in ("artwork","tables","captions") and not query(<submission-source-footnote>).any(x=>x.value==e.note.location()) and not query(<export-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let notes()=context{
    let ns=query(selector(<ppp-note>).before(here()))
    if ns.len()>0 or present("endnotes"){
      heading(numbering:none)[Notes]
      for m in ns{block(width:100%,above:lead,below:lead,[#m.value.n. #m.value.body])}
      if present("endnotes"){s("endnotes")}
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
    }else{oni-figure-layout(p);if p.kind==image{let alts=image-description(p.body).filter(has).filter(v=>v!=number-text(p.title));block(width:100%,above:3pt,[Alt text: #if alts.len()>0{alts.join("; ")}else{[Description not supplied.]}])}}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(t)))}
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n about here\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(left,[(Fig. #n here)]))}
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
  let article-type=g("article_type",d:"feature")
  let article-label=if article-type=="review"{"Review"}else if article-type=="key-concepts"{"Key Concepts"}else if article-type=="case"{"Philosophical Case Conference"}else if article-type=="commentary"{"Commentary"}else if article-type=="response"{"Response to commentary"}else{"Feature article"}
  let article-title=if article-type in ("review","key-concepts") and not meta.title.starts-with(article-label+":"){article-label+": "+meta.title}else{meta.title}
  let title-block()={title(t:article-title);if has(g("word_count")){block([Word count: #g("word_count")])}}
  let required(t,k)={heading(numbering:none,t);if present(k){s(k);parbreak()}}
  let title-doc()=if named{
    title-block();block([Article type: #article-label]);identity()
    required("Authors' highest qualifications","author-qualifications")
    required("Declaration on Ethical Requirements","ethics");section("Informed consent","consent")
    heading(numbering:none)[Declaration of Potential Conflicts of Interests and Funding];s("conflicts");parbreak();s("funding")
    required("Declaration on the use of Generative Artificial Intelligence","ai-use")
    required("Declaration on accuracy of all references","reference-accuracy")
    if article-type not in ("commentary","response") or present("suggested-reviewers"){required("Suggested referees","suggested-reviewers")}
    section("Referees not preferred","opposed-reviewers")
    required("Biographical paragraph for each author","biography")
    section("Acknowledgements","acknowledgements");section("Permissions","permissions")
  }
  let coi()=if named{if present("conflicts"){section("Competing interests","conflicts")}else if g("no_competing_interests",d:false){heading(numbering:none)[Competing interests];block([The author(s) declare none.])}}else{section("Competing interests","conflicts-blind")}
  let captions()={deferred(image,captions-only:true);section("Additional figure captions","figure-legends")}
  if mode in ("artwork","captions","tables"){
    title(t:if mode=="tables"{[Tables]}else if mode=="captions"{[Illustration captions]}else{[Illustrations]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table);section("Table notes","table-legends")}
    else if mode=="captions"{captions();if not meta.is_blind{section("Permissions","permissions")}}
    else{deferred(image,artwork:true)}
  }else if mode=="title"{title-doc()}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");s("supplementary")}
  else if mode=="cover"{if named{title();identity();section("Cover letter","cover-letter")}}
  else if mode=="response"{if named{section("Response to reviewers","reviewer-response")}}
  else{
    title(t:article-title)
    if named and mode!="complete"{identity()}
    if article-type not in ("commentary","response") or mode=="complete"{abstract()}else if present("abstract") or meta.keywords_list.len()>0{notice("Abstract and keywords are excluded for invited commentaries; they remain in the complete manuscript.","邀评不交摘要关键词，内容保留完整稿。","邀評不交摘要關鍵詞，內容保留完整稿。")}
    if article-type not in ("commentary","response") and (present("body") or present("figures") or present("tables") or present("appendix")){if has(article-title) or present("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true)}}
    if mode=="complete"{main-text()}else{capture(main-text(),tables:true)}
    section("Ethical requirements","ethics-blind");section("Informed consent","consent-blind")
    section("AI disclosure","ai-use-blind")
    section("Abbreviations","abbreviations")
    notes();refs()
    if mode=="complete"{section("Figure captions","figure-legends");section("Table notes","table-legends");if named{pagebreak(weak:true);title-doc()}}
    else{if present("figure-legends") or present("table-legends"){notice("Captions and notes accompany the separate illustrative materials.","图表说明随独立图表另交。","圖表說明隨獨立圖表另交。")};if named{notice("Author information and declarations accompany the separate title document.","作者资料及声明随独立题页另交。","作者資料及聲明隨獨立題頁另交。")}}
    if mode=="complete"{section("Supplementary material","supplement");s("supplementary");if named{section("Cover letter","cover-letter");section("Response to reviewers","reviewer-response")}}
    else if present("supplement") or present("supplementary"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
  }
}
