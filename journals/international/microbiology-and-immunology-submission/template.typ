#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(if meta.is_blind and k in ("consent","data-availability") {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind and mode in ("complete","main","title")
  let type-name=g("article_type",d:"original")
  let article=("original":"Original Article","note":"Note","review":"Review","mini-review":"Mini-Review","letter":"Letter to the Editor").at(type-name,default:"Original Article")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:6pt,spacing:8pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,sticky:true,above:12pt,below:8pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:12pt,style:"italic")
  set math.equation(numbering:"[1]",supplement:[Eq.])
  show ref: r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering=="[1]"{
      link(e.location(),[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:8pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show footnote: f=>[ (#f.body)]
  show footnote.entry: _=>[]
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  let table-body(body,after:none,note:none)={
      counter("journal-table-note").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("journal-table-note").step()
            context {
              let n=counter("journal-table-note").get().first()
              let mark=("†","‡","§","¶","††","‡‡").at(n - 1,default:str(n))
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <journal-table-note>]
            }
          }
          body
        }
        after
        if note!=none{block(width:100%,above:4pt,align(left,note))}
        context {
          for item in query(selector(<journal-table-note>).after(start).before(here())){
            block(width:100%,above:4pt,align(left,[#super(item.value.mark) #item.value.body]))
          }
        }
      }
  }
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(6pt,weak:true)}
      table-body(parts.body,after:if not parts.above{v(6pt,weak:true)+parts.captions},note:parts.note)
    }else{
      oni-figure-layout(parts)
    }
  })
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:12pt,leading:6pt,entry-spacing:8pt,hanging-indent:18pt)}else{m}
    }
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let children=a.fields().at("children",default:(a,))
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..ns)=>{let vals=ns.pos();if vals.len()==1{[Appendix #numbering("I",vals.first())]}else{numbering("I.1",..vals)}},supplement:[Appendix])
    set figure(numbering:n=>[#numbering("I",calc.max(1,counter(heading).get().first())).#n])
    set math.equation(numbering:n=>[[#numbering("I",calc.max(1,counter(heading).get().first())).#n]])
    show heading.where(level:1): h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    a;parbreak()
  }
  let title()={
    if has(meta.title){block(width:100%,strong(article));block(width:100%,above:6pt,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if authors.len()>0{
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,[#a.name: ORCID #a.orcid])}}
      for a in authors.filter(a=>has(a.at("email",default:"")) and not a.at("corresponding",default:false)){block(width:100%,[#a.name: #a.email])}
      if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
      if has(g("correspondence_fax")){block(width:100%,[Fax: #g("correspondence_fax")])}
      if has(g("present_address")){block(width:100%,[Present address: #g("present_address")])}
    }
    if named and has(g("running_title")){block(width:100%,[#strong[Running title:] #g("running_title")])}
    if has(meta.title){block(width:100%,[#strong[Subject section:] #g("subject_section",d:"Bacteriology")])}
    if has(g("specified_field")){block(width:100%,[#strong[Specified field:] #g("specified_field")])}
  }
  let capture-art(content, source-only:false, markers:true) = {
    show figure.where(kind:image):set figure(alt:"Figure is collected for its designated output.")
    show figure.where(kind:table):set figure(alt:"Table is collected for its designated output.")
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<submission-collected>])
      if markers and not source-only{block(width:100%,above:6pt,below:6pt,[Insert #f.supplement #n here.])}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<submission-collected>#if markers and not source-only{block(width:100%,above:6pt,below:6pt,[Insert unnumbered table here.])}])
    }
    if source-only{
      show selector(text).or(heading).or(ref).or(math.equation).or(footnote).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k, legends:false, picture-only:false)=context {
    let items=query(<submission-collected>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
        let caption=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
        if not legends and (i>0 or mode not in ("figures","tables")){pagebreak(weak:true)}
        if k==table{
          if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
          table-body(x.body,note:x.note)
        }else{
          if not legends{align(center,x.body)}
          if not picture-only and caption!=none{block(width:100%,above:6pt,caption)}
          else if picture-only and x.n!=none{block(width:100%,above:6pt,[#x.supplement #x.n])}
        }
        if not picture-only{
          if x.translated!=none{block(x.translated)}
          if k!=table{if x.note!=none{block(x.note)};x.footnotes}
        }
      }
  }
  let private-end()=if named{
    section("author-contributions","Author Contributions")
    section("funding","Funding")
    section("acknowledgements","Acknowledgements")
    section("competing-interests","Disclosure")
    section("declaration","Declaration")
  }
  if mode=="title"{title();private-end();section("ethics-statement","Ethics approval");section("consent","Patient consent")}
  if mode in ("complete","main"){
    title()
    if named{private-end();section("ethics-statement","Ethics approval");section("consent","Patient consent")}
    if not named and has(meta.title){block(width:100%,strong(meta.title))}
    if has(s("body")) or has(s("abstract")){if has(meta.title){pagebreak(weak:true)}}
    if has(s("abstract")){
      if type-name!="letter" or mode=="complete"{section("abstract","Abstract")}
      else{block(width:100%,[Letters do not require an abstract. Review the complete copy or incorporate the text into the letter.])}
    }
    if terms.len()>0{
      if type-name!="letter" or mode=="complete"{block(width:100%,[#strong[Keywords:] #terms.sorted().join(", ")])}
      else{block(width:100%,[Letters do not require keywords. Review the complete copy or incorporate the terms into the letter.])}
    }
    section("highlights","Practitioner Points")
    if has(s("body")) or has(s("ai-declaration")){
      capture-art({
      if not has(s("ai-declaration")) { s("body") } else {
        let body=s("body")
        let nodes=if has(body){body.fields().at("children",default:(body,))}else{()}
        let methods=([Methods],[Materials and Methods],[Materials & Methods],[Materials and methods],[MATERIALS AND METHODS],[METHODS],[Methodology],[Experimental Procedures])
        let stop=([Results],[Discussion],[Results and Discussion],[Conclusion],[Conclusions],[RESULTS],[DISCUSSION])
        let method-index=nodes.position(n=>n.func()==heading and n.body in methods)
        let insertion=if method-index!=none{
          let lev=nodes.at(method-index).fields().at("depth",default:1)
          let next=nodes.slice(method-index+1).position(n=>n.func()==heading and n.fields().at("depth",default:1)<=lev)
          if next!=none{method-index+1+next}else{nodes.len()}
        }else{nodes.position(n=>n.func()==heading and n.body in stop)}
        if insertion==none{insertion=nodes.len()}
        for (i,n) in nodes.enumerate(){
          if i==insertion{
            if method-index==none{heading(numbering:none)[Methods]}
            block(width:100%,[#strong[AI disclosure.] #s("ai-declaration")])
            parbreak()
          }
          n
        }
        if insertion==nodes.len(){
          if method-index==none{heading(numbering:none)[Methods]}
          block(width:100%,[#strong[AI disclosure.] #s("ai-declaration")])
        }
      }
      })
      parbreak()
    }
    private-end()
    section("ethics-statement","Ethics statement")
    section("consent","Consent")
    section("data-availability","Data availability")
    bib()
    if has(s("appendix")){capture-art(appendix())}
    if has(s("tables")){capture-art(s("tables"),markers:false)}
    if has(s("figures")){capture-art(s("figures"),markers:false)}
    section("figure-legends","Figure legends")
    deferred(image,legends:true)
    deferred(table)
    deferred(image,picture-only:true)
    if has(s("supporting-information")){
      if mode=="complete"{section("supporting-information","Supplementary material")}
      else{block(width:100%,oni-export-notice("Supporting information: Submit this separately. Select “Supplementary material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。"))}
    }
    section("abbreviations","Abbreviations")
  }
  if mode=="figures"{
    set page(numbering:none)
    capture-art(s("body"),source-only:true)
    if has(s("appendix")){capture-art(appendix(),source-only:true)}
    capture-art(s("figures"),source-only:true)
    deferred(image)
  }
  if mode=="tables"{
    capture-art(s("body"),source-only:true)
    if has(s("appendix")){capture-art(appendix(),source-only:true)}
    capture-art(s("tables"),source-only:true)
    deferred(table)
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    section("supporting-information","Supplementary material")
    if has(s("supporting-information")){bib()}
  }
}
