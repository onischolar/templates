#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let lines=g("line_numbers",d:true) and mode in ("manuscript","complete")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover","response")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:0.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if lines
  show selector(raw).or(figure).or(footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show image.where(alt:none):set image(alt:"Image description not supplied.")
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
  show footnote.entry:e=>context{if mode not in ("artwork","tables","captions") and not query(<submission-source-footnote>).any(x=>x.value==e.note.location()) and not query(<export-table-note>).any(x=>x.value.loc==e.note.location()){e}}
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,t))}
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
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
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
    if present("abstract-contribution"){block([#strong[Contribution:] #s("abstract-contribution")])}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  }
  let appendix()=section("Appendix A","appendix")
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n about here]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement #n about here]))}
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
      if captions-only{caption;if kind==image{let values=r.alt-values.filter(has);if values.len()>0{block([Alt text: #values.join("; ")])}else{block([Alt text: Image description required.])}}}else if kind==table{caption;table-body(r.body)}else if artwork{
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
    let k=if named{"ethics"}else{"ethics-blind"}
    let body=s("body")
    let pieces=if body==none{()}else{body.at("children",default:(body,))}
    let methods=pieces.position(x=>x.func()==heading and (x.at("level",default:auto)==1 or (x.at("level",default:auto)==auto and x.at("depth",default:1)==1)) and number-text(x.body) in ("Methods","Method","Research methods","Methodology","Materials and methods"))
    if present(k) and methods!=none{
      let after=range(methods+1,pieces.len()).find(i=>pieces.at(i).func()==heading and (pieces.at(i).at("level",default:auto)==1 or (pieces.at(i).at("level",default:auto)==auto and pieces.at(i).at("depth",default:1)==1)))
      let end=if after==none{pieces.len()}else{after}
      pieces.slice(0,end).join();heading(level:2,numbering:none)[Ethical considerations];s(k);pieces.slice(end).join()
    }else{if body!=none{body};section("Ethical considerations",k)}
    appendix();s("figures");s("tables")
  }
  let title-block()={title();if has(g("word_count")){block([Word count: #g("word_count")])}}
  let coi()=if named{section("Competing interests","conflicts")}else{section("Competing interests","conflicts-blind")}
  let captions()={deferred(image,captions-only:true);section("Additional figure captions","figure-legends")}
  if mode in ("artwork","captions","tables"){
    title(t:if mode=="tables"{[Tables]}else if mode=="captions"{[Illustration captions]}else{[Illustrations]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table);section("Table notes","table-legends")}
    else if mode=="captions"{captions();if not meta.is_blind{section("Permissions","permissions")}}
    else{deferred(image,artwork:true)}
  }else if mode=="title"{title-block();identity();coi();if named{section("Acknowledgements","acknowledgements");section("Funding","funding")}}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");s("supplementary")}
  else if mode=="cover"{if named{title();identity();section("Cover letter","cover-letter")}}
  else if mode=="response"{if named{section("Response to reviewers","reviewer-response")}}
  else{
    title-block();if named{identity()}
    abstract();main-text()
    if named{
      section("Acknowledgements","acknowledgements");coi();section("Author contributions","author-contributions");section("Funding information","funding")
      section("Data availability","data-availability");section("Disclaimer","disclaimer");section("AI disclosure","ai-use")
    }else{
      coi();section("Author contributions","author-contributions-blind");section("Funding information","funding-blind")
      section("Data availability","data-availability-blind");section("Disclaimer","disclaimer-blind");section("AI disclosure","ai-use-blind")
    }
    refs();section("Figure captions","figure-legends");section("Table notes","table-legends")
    if not meta.is_blind{section("Permissions","permissions")}
    if mode=="complete"{section("Supplementary material","supplement");s("supplementary");if named{section("Cover letter","cover-letter");section("Response to reviewers","reviewer-response")}}
    else if present("supplement") or present("supplementary"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
  }
}
