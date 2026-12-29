#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","review-copy", "manuscript")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),if has(g("short_title")){upper(g("short_title"))}else{[]},counter(page).display("1"))
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading.where(level:6):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>context if c.kind in (table,image){
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      align(left,[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}]#linebreak()#emph(c.body)])
    })
  }else{c}
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let uname(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
    let aff(a)=a.at("affiliation_list",default:()).map(uname).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    let matches=people.filter(a=>a.name==g("present_address_author"))
    let owner=if matches.len()==1{matches.first()}else{none}
    for (i,a) in people.enumerate(){
      block(width:100%,sticky:true,[#strong(a.name)#if has(mark(a)){super(mark(a))}#if has(a.at("present_address",default:"")) or (a==owner and present("present-address")){footnote([Present address: #a.at("present_address",default:"")#if a==owner and present("present-address"){if has(a.at("present_address",default:"")){linebreak()};s("present-address")}])}])
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    if owner==none{section("Present address","present-address")}
    section("Correspondence","contact-details")
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{[]})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,align(center,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}])))
        if cuts.len()==0{heading(level:1)[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5,6))
      }
    }
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — source artwork supplied separately.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here\]]))}
      ])
      if source-only{
        show text:none
        show selector(raw).or(quote).or(line).or(rect):none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if kind==image and not artwork and rows.len()>0 {pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,r) in rows.enumerate(){
      if kind==table or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;r.body}else if artwork{
        {
          set par(first-line-indent:0pt)
          if r.title!=none{
            block(width:100%,above:10pt,below:6pt,sticky:true,align(left,[#strong[#r.supplement #r.n]#linebreak()#emph(r.title)]))
          }
          align(center,r.body)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let title-fields()={
    title()
    identity()
    if named{
      if has(g("word_count")){block([*Word count:* #g("word_count")])}
      section("Author note","author-note")
      section("Acknowledgments","acknowledgements")
      section("Declaration of competing interests","conflicts")
      section("Funding","funding")
      section("Author contributions (CRediT)","author-contributions")
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
      section("Data availability","data-availability")
      section("AI use declaration","ai-declaration")
    }
  }
  let separate(k,en,zh,tw)=if present(k){notice(en,zh,tw)}
  if mode=="title"{title-fields()}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    title(t:[Separate artwork])
    capture({s("body");s("figures");s("tables");appendix()},source-only:true)
    deferred(image,artwork:true)
  }
  else if mode=="supplement"{
    title(t:[Supplementary material])
    title()
    s("supplement")
    refs()
  }
  else if mode=="highlights"{title(t:[Highlights]);s("highlights")}
  else if mode=="graphical-abstract"{title(t:[Graphical abstract]);show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}
  else{
    title()
    if g("article_type",d:"regular")=="brief"{block(align(center,emph[Brief report]))}
    if named{identity()}
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
    if present("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if present("abstract") and present("body"){pagebreak(weak:true);title()}
    let flow-body()={
      show heading.where(level:1):h=>context{if h.body==[Introduction] and counter(heading).at(h.location()).first()<=2{none}else{h}}
      oni-run-in-headings(s("body"),levels:(4,5,6))
    }
    if mode=="manuscript"{flow-body();s("tables");s("figures")}
    else{flow-body();s("tables");s("figures")}
    section("Data availability (anonymized)","anonymous-data-availability")
    section("AI use declaration (anonymized)","anonymous-ai-declaration")
    if named{
      section("Funding","funding")
      section("Author contributions (CRediT)","author-contributions")
      section("Data availability","data-availability")
      section("AI use declaration","ai-declaration")
      section("Acknowledgments","acknowledgements")
      section("Declaration of competing interests","conflicts")
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
      section("Author note","author-note")
    }
    refs()
    appendix()
    if mode=="manuscript" and g("article_type",d:"regular")=="brief"{
      context if query(figure.where(kind:image)).len()+query(table).len()>2{
        notice("Brief reports allow at most two figures and tables combined. All content is retained for review.","短篇报告图表合计最多两项，当前全部内容保留供核对。","短篇報告圖表合計最多兩項，當前全部內容保留供核對。")
      }
    }
    if mode=="review-copy"{
      section("Supplementary material","supplement")
      section("Highlights","highlights")
      {show figure.where(kind:image):set figure(numbering:none);section("Graphical abstract","graphical-abstract")}
    }else{
      separate("supplement","Supplementary material is supplied separately.","补充材料需单独提交。","補充資料須另交。")
      separate("highlights","Highlights are supplied separately.","研究亮点需另交。","研究亮點須另交。")
      separate("graphical-abstract","Graphical abstract is supplied separately.","图形摘要需另交。","圖形摘要須另交。")
    }
  }
}
