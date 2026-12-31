#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k}, default: [])
  let has(x) = x not in (none, "", [], [ ], ())
  let mode = meta.at("document_part", default: "main")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = authors.map(units).flatten().dedup(key:u=>u.name)
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0 {
    let eligible=authors.filter(a=>has(a.at("email",default:"")))
    if eligible.len()>0 {contacts=(eligible.first(),)}
  }
  let section(k,title) = if has(s(k)) {
    let c=s(k)
    let nodes=c.at("children",default:(c,))
    if not nodes.any(x=>x.func()==heading and x.at("depth",default:1)==1) {heading(numbering:none,title)}
    c
    parbreak()
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:11pt,leading:5pt,entry-spacing:6pt,hanging-indent:16pt)}
    else {s("bib_manual")}
  }
  let oni-export-notice(en,cn,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{cn}else{en}
  let notice(en,cn,tw) = block(width:100%,above:5pt,below:5pt,text(style:"italic",oni-export-notice(en,cn,tw)))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:10pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:17pt,below:9pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  show heading.where(level:6):set text(weight:"regular",size:11pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.45pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let titlepage()={
    if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
    if has(meta.at("running_title",default:"")){block(width:100%,below:8pt,[*Running title:* #meta.running_title])}
    if named and authors.len()>0 {
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u.name])}
      for a in authors {
        let address=a.at("address",default:"")
        if has(address) and not units(a).any(u=>address==u.name){block(width:100%,[#a.name: #address])}
        if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
          block(width:100%,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("orcid",default:"")){[, ORCID: #a.orcid]}])
        }
      }
      for a in contacts{block(width:100%,[*Corresponding author:* #a.name])}
      section("correspondence",[Correspondence])
      section("present-addresses",[Present addresses])
      if has(s("acknowledgements")) or has(s("funding")){
        heading(numbering:none)[Acknowledgments]
        if has(s("acknowledgements")){s("acknowledgements");parbreak()}
        if has(s("funding")){[*Funding:* #s("funding")];parbreak()}
      }
      section("competing-interests",[Conflict of interest])
      section("ethics-statement",[Ethics approval])
      section("patient-consent",[Patient consent])
      section("clinical-trial-registration",[Clinical trial registration])
      section("permissions",[Permissions])
    }
  }
  let table-body(body)=context {
    let start=here()
    counter("ng-table-note").update(0)
    {
      show footnote:f=>{
        counter("ng-table-note").step()
        context {
          let mark=str(counter("ng-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ng-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<ng-table-note>).after(start).before(here())) {
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show footnote.entry:f=>context {if not query(<ng-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<ng-hidden-note>).any(m=>m.value==f.note.location()){f}}
  show: oni-figures.with(layout:p=>{
    if p.kind==table {
      p.words
      if p.above {p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above {v(6pt,weak:true);p.captions}
      if p.note!=none {block(width:100%,above:4pt,p.note)}
    } else {oni-figure-layout(p)}
  })
  let record(f,marker:false)=context {
    let p=oni-parts(f)
    if p!=none {
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<ng-art>])
      if marker {
        block(width:100%,above:6pt,below:4pt,[#f.supplement #n. #p.title])
        if f.kind==image {notice("Figure supplied separately; select Separate figures under Document output.","图另行提交，请选择独立图件。","圖另行提交，請選擇獨立圖件。")}
        else {notice("Table supplied separately; select Separate tables under Document output.","表另行提交，请选择独立表格。","表另行提交，請選擇獨立表格。")}
        if p.translated!=none{block(p.translated)}
        if p.note!=none{block(p.note)}
      }
    }
  }
  let source(content,only:false)={
    show figure.where(kind:image):set figure(alt:"Figure collected for its designated output.") if not only
    show figure.where(kind:table):set figure(alt:"Table collected for its designated output.") if not only
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>record(f,marker:not only)
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<ng-art>])
    }
    if only {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<ng-hidden-note>])}
      pdf.artifact(content)
    } else {content}
  }
  let displays()=("body","tables","figures").map(s).filter(has).join()
  let replay(kind)=context {
    for (i,x) in query(<ng-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0{pagebreak(weak:true)}
      let cap=if x.n!=none or x.title!=none{[#x.supplement #x.n. #x.title]}
      if kind==table and cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
      if kind==table{table-body(x.body)}else{align(center,x.body)}
      if kind==image and cap!=none{block(width:100%,above:6pt,cap)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let supplement()={
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:17pt,below:9pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
    if has(s("supporting-information")) or has(s("supplementary")){
      heading(numbering:none)[Supporting information]
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      s("supporting-information")
      s("supplementary")
    }
  }
  if mode in ("figures","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source(displays(),only:true)
    replay(if mode=="tables"{table}else{image})
    return
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    supplement()
    refs()
    return
  }
  titlepage()
  section("data-availability",[Data availability statement])
  section("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,above:4pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  if mode=="revision"{
    source(s("body"))
    context {
      if query(<ng-art>).any(m => m.value.kind == table and m.value.n == none) {
        notice("Uncaptioned tables are included in the Separate tables export.","无题名表格已收入独立表格导出。","無題名表格已收入獨立表格匯出。")
      }
    }
  }else{s("body")}
  if named {section("author-contributions",[Author contributions])}
  section("ai-declaration",[AI disclosure])
  refs()
  if mode=="revision"{
    source(s("tables"))
    source(s("figures"))
  }else{
    section("tables",[Tables])
    section("figures",[Figures])
  }
  section("figure-legends",[Figure legends])
  if mode=="preview"{supplement()}
  else if ("appendix","supporting-information","supplementary").any(k=>has(s(k))){
    notice("Appendix and supporting information: select Supporting information under Document output for the separate file.","附录和补充材料另交，请选择独立补充材料。","附錄和補充材料另交，請選擇獨立補充材料。")
  }
}
