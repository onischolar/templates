#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let locale-notice(en,zh,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"complete")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","biography", "complete", "manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",header:context {
    set text(size:12pt)
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),if has(title){upper(title)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false,leading:10pt)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:3))): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): it=>strong([#it.body. ])
  show heading.where(level:5): it=>strong(emph([#it.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt,sticky:true)
  show figure.caption: it => context if it.kind in (table,image) {
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
      align(left,[#strong[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering)]}]#linebreak()#emph(it.body)])
    })
  } else {it}
  show figure.where(kind:table).or(figure.where(kind:image)): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true): oni-raw-block
  let first-title(t:title) = if has(t) {block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    if available("abstract") {
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        s("abstract")
      }
      parbreak()
    }
    if meta.keywords_list.len()>0 { block(width:100%, [#h(.5in)#emph[Keywords:] #meta.keywords_list.join(", ")]) }
  }
  let title-page() = {
    v(48pt)
    first-title()
    if authors.len()>0 {
      let idx(a)=affiliations(a).map(u=>str(all-aff.position(v=>v==u)+1)).join(",")
      let distinct=all-aff.len()>1
      align(center,authors.map(a=>[#a.name#if distinct and idx(a)!=""{super(idx(a))}]).join(", ",last:" and "))
      for (i,u) in all-aff.enumerate() {
        block(width:100%,align(center,[#if distinct{super(str(i+1))}#u]))
      }
    }
    if available("author-note") or available("contact-details") or authors.any(a=>("email","orcid","phone","address").any(k=>has(a.at(k,default:"")))) {
        v(24pt)
        heading(numbering:none)[Author Note]
        s("author-note")
        s("contact-details")
        for a in authors {
          let fields=("orcid","address","email","phone").map(k=>a.at(k,default:"")).filter(has)
          if fields.len()>0 {
            block(width:100%,[#a.name: #fields.join("; ")])
          }
        }
    }
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private() = {
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
  }
  let mark(it)=context {
        let n=counter(figure.where(kind:it.kind)).at(it.location()).first()
        block(width:100%,above:12pt,below:12pt,align(center,locale-notice([Insert #it.supplement #numbering(it.numbering,n) here. #text(style:"italic",[Submit separately. Select “#if it.kind==table{[Separate tables for submission]}else{[Separate figures for submission]}” under Export file.])],[请在此插入#if it.kind==table{[表]}else{[图]} #numbering(it.numbering,n)。#text(style:"italic",[请在“导出文件”中选择“#if it.kind==table{[独立表格（投稿）]}else{[独立图件（投稿）]}”另行生成。])],[請在此插入#if it.kind==table{[表]}else{[圖]} #numbering(it.numbering,n)。#text(style:"italic",[請在「匯出檔案」中選擇「#if it.kind==table{[獨立表格（投稿）]}else{[獨立圖件（投稿）]}」另行產生。])])))
      }
  let appendix() = {
    let material=s("appendix")
    if has(material) {
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count) {
        pagebreak(weak:true)
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          show figure.where(kind:image):set figure(alt:"Figure supplied separately.") if mode=="manuscript"
          show figure.where(kind:table):set figure(alt:"Table supplied separately.") if mode=="manuscript"
          show figure.where(kind:image).or(figure.where(kind:table)):it=>if mode=="manuscript"{mark(it)}else{it}
          show heading.where(level:1): it=>block(width:100%,above:12pt,below:15.6pt,sticky:true,align(center,[#strong[Appendix#if count>1{[ #letter]}]#linebreak()#if it.body!=[Appendix]{strong(it.body)}]))
          if cuts.len()==0 {heading(level:1,[Appendix])}
          flow(pieces.slice(start,end).join(),levels:(4,5))
        }
      }
    }
  }
  if mode=="title" {if named{title-page();private()}else{first-title()}}
  else if mode=="supplement" {suppl();appendix();if available("supplement") or available("appendix"){refs()}}
  else if mode=="abstract" {abstract()}
  else if mode=="figures" or mode=="tables" {
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
    let k=if mode=="figures"{image}else{table}
    let record(f)=context {
      let p=oni-parts(f)
      if p!=none and f.kind==k{
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        [#metadata((kind:f.kind,n:numbering(f.numbering,n),supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jlr-export>]
      }
    }
    let bare(t)=if k==table{context{pdf.artifact([#metadata((raw:true,kind:table,body:t))<jlr-export>])}}
    {
      show selector(text).or(heading,math.equation,ref):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      show figure.where(kind:image):set figure(alt:"Figure supplied separately.")
      show figure.where(kind:table):set figure(alt:"Table supplied separately.")
      show figure.where(kind:image).or(figure.where(kind:table)):record
      show table:bare
      s("body")
      {
        if k==image {s("figures")}else{s("tables")}
      }
      let material=s("appendix")
      if has(material){
        let pieces=if material.has("children"){material.children}else{(material,)}
        let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,cuts.len())){
          let start=if i==0{0}else{cuts.at(i)}
          let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
          let letter=numbering("A",i+1)
          counter(figure.where(kind:k)).update(0)
          {
            set figure(numbering:n=>[#letter#n])
            pieces.slice(start,end).join()
          }
        }
      }
    }
    counter(footnote).update(0)
    context {
      let all=query(<jlr-export>).map(x=>x.value)
      let selected=calc.max(0,int(calc.floor(g("display_index",d:0))))
      let items=if selected>0{all.slice(calc.min(selected - 1,all.len()),calc.min(selected,all.len()))}else{all}
      if selected>all.len(){block([No #if k==image{[figure]}else{[table]} with index #selected.])}
      for (i,x) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        if x.at("raw",default:false){x.body;continue}
        if x.title!=none {
          block(width:100%,sticky:true,above:12pt,below:12pt,align(left,[#strong[#x.supplement #x.n]#linebreak()#emph(x.title)]))
        }
        x.body
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }
    }
  }
  else {
    if named{title-page()}else if has(title){v(48pt);first-title()}
    if available("abstract") or meta.keywords_list.len()>0 {pagebreak(weak:true);abstract()}
    if available("body") and (has(title) or available("abstract")) {pagebreak(weak:true)}
    let doc=s("body")
    let bits=if has(doc) and doc.has("children"){doc.children}else{(doc,)}
    let heading-first=bits.find(v=>v!=none and v.func()==heading)
    let intro=heading-first!=none and heading-first.body in ([Introduction],[INTRODUCTION])
    if not intro and available("body"){first-title()}
    {
      show ref:r=>context {
        let f=r.element
        if mode=="manuscript" and f!=none and f.func()==figure and f.kind in (image,table) {
          let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
          [#f.supplement #numbering(f.numbering,n)]
        }else{r}
      }
      show figure.where(kind:image):set figure(alt:"Figure supplied separately.") if mode=="manuscript"
      show figure.where(kind:table):set figure(alt:"Table supplied separately.") if mode=="manuscript"
      show figure.where(kind:image).or(figure.where(kind:table)):it=>if mode=="manuscript"{mark(it)}else{it}
      show heading.where(level:1): it=>if intro and it.body in ([Introduction],[INTRODUCTION]) {first-title()}else{it}
    let pos=bits.position(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Method],[Methods],[METHOD],[METHODS]))
    let statements()={
      section("Ethics approval","ethics-blind")
      section("Informed consent","consent-blind")
      section("Data availability","data-availability-blind")
    }
    if pos!=none and (available("ethics-blind") or available("consent-blind") or available("data-availability-blind")){
      let next=range(pos+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).depth==1)
      let at=if next==none{bits.len()}else{next}
      flow(bits.slice(0,at).join(),levels:(4,5))
      statements()
      flow(bits.slice(at).join(),levels:(4,5))
    }else{flow(doc,levels:(4,5));statements()}
    }
    if named{private()}
    refs()
    if mode!="manuscript" and available("tables"){pagebreak(weak:true);s("tables")}
    if mode!="manuscript" and available("figures"){pagebreak(weak:true);s("figures")}
    appendix()
    if mode in ("review-copy","complete") {section("Supplementary material","supplement")}
    if mode in ("complete","manuscript") and ("ethics","consent-participate","consent-publication","data-availability").any(available) {
      block(width:100%,text(style:"italic",locale-notice("Ethics, consent or data availability statements: Select “Named title page” to export them.","伦理、同意或数据可用性声明：请选择“具名题名页”导出。","倫理、同意或資料可用性聲明：請選擇「具名題名頁」匯出。")))
    }
    if mode == "manuscript" {
      for (key,msg) in (("tables",locale-notice("Tables: Submit this separately. Select “Separate tables for submission” under Export file to create it.","表格需另交。请在“导出文件”中选择“独立表格（投稿）”生成文件。","表格須另行提交。請在「匯出檔案」中選擇「獨立表格（投稿）」產生檔案。")),("figures",locale-notice("Figures: Submit this separately. Select “Separate figures for submission” under Export file to create it.","图件需另交。请在“导出文件”中选择“独立图件（投稿）”生成文件。","圖件須另行提交。請在「匯出檔案」中選擇「獨立圖件（投稿）」產生檔案。")),("supplement",locale-notice("Supplementary material: Submit this separately. Select “Supplementary material” under Export file to create it.","补充材料需另交。请在“导出文件”中选择“独立补材”生成文件。","補充材料須另行提交。請在「匯出檔案」中選擇「獨立補材」產生檔案。"))) {
        if available(key) { block(width:100%, above:6pt, below:6pt, text(style:"italic", msg)) }
      }
    }
  }
}
