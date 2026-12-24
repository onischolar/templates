#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let get(k) = meta.at(k,default:"")
  let has(k) = slots.at(k,default:[]) != []
  let serif = (..latin-serif,..zh-serif)
  let sans = (..latin-sans,..zh-sans)
  let fs = zh-fangsong
  let plain(c) = if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join() } else if c.has("body") { plain(c.body) } else { "" }
  let split(v) = if v == "" or v == none { () } else { v.split(regex("\\s*[；;]\\s*")).filter(x => x!="") }
  let au(a,k) = a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>if k=="affiliation_en" and u.at("name_en",default:"")!=""{u.name_en}else{u.name})
  let units = authors.map(a => au(a,"affiliation")).flatten().dedup()
  let first = authors.first(default:(:)).at("name",default:"")
  let raw-title = if get("running_title") != "" { get("running_title") } else { meta.title }
  let short = if raw-title.clusters().len()>22 { raw-title.clusters().slice(0,22).join()+"…" } else { raw-title }
  let cn = [分析化学]
  let en = [Chinese Journal of Analytical Chemistry]
  let vol = if get("volume")!="" { [第#get("volume")卷] } else { [] }
  let issue = if get("issue")!="" { [第#get("issue")期] } else { [] }
  let start = if get("start_page").match(regex("^[0-9]{1,6}$"))!=none { int(get("start_page")) } else { 1 }
  let pitch = 15.75pt
  let row(l,c,r) = grid(columns:(1fr,3fr,1fr), align:(left,center,right), l,c,r)
  let header = context {
    let p = counter(page).get().first()
    let folio = str(start+p - 1)
    set text(size:9pt)
    set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:1pt)
    if p==1{
      move(dy:19.7pt,block({
        row(vol,cn,issue)
        v(6.6pt);row(get("issue_date"),en,get("page_range"))
        v(2.5pt);line(length:100%,stroke:.85pt);v(1.1pt);line(length:100%,stroke:.35pt)
      }))
    }else{
      if calc.even(p) { row(folio,cn,vol) } else { row(issue,[#if first!=""{first+if authors.len()>1{"等："}else{"："}}#short],folio) }
      v(1.5pt);line(length:100%,stroke:.6pt)
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:51.05pt,top:85.05pt,bottom:70.9pt),header:header,header-ascent:18.25pt,numbering:none)
  set text(font:serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:pitch - 10.5pt,spacing:pitch - 10.5pt)
  let line-text(body,s:9pt,font:serif,target:pitch,adj:center,above:0pt,below:0pt) = align(adj,block(above:above,below:below,{
    set text(font:font,size:s)
    let gap = calc.max(2pt,target - s)
    set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
    body
  }))
  let people(english:false) = {
    let key = if english { "name_en" } else { "name" }
    let people = authors.filter(a=>a.at(key,default:"")!="")
    let many = units.len()>1
    if people.len()>0 {
      line-text(people.map(a=>{
        let nums = if many { au(a,"affiliation").dedup().map(u=>str(units.position(x=>x==u)+1)).join(",") } else { "" }
        let star = if a.at("corresponding",default:false) { "*" } else { "" }
        [#a.at(key)#if nums+star!=""{super(nums+star)}]
      }).join(if english{", "}else{"，"}),s:if english{10.5pt}else{14pt},font:if english{serif}else{fs},target:if english{15.75pt}else{21pt},above:3.55pt,below:3.55pt)
      let places = if english {
        units.map(u => people.map(a=>{
          let i=au(a,"affiliation").position(x=>x==u)
          if i==none{""}else{au(a,"affiliation_en").at(i,default:"")}
        }).find(s=>s!=""))
      }else{units}
      for (i,u) in places.enumerate(){
        if u!=none and u!="" {
          let loc = if many { [#super(str(i+1))#h(.35em)#u] } else { [#u] }
          line-text(if english{emph(loc)}else{loc},s:if english{10.5pt}else{9pt})
        }
      }
    }
  }
  set heading(numbering:"1.1")
  show heading: hd=>{
    let large = hd.depth == 1 and hd.numbering != none
    let sz = if large {14pt}else{10.5pt}
    set text(font:sans,size:sz,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:calc.max(2pt,pitch - sz))
    block(sticky:true,above:3pt,below:2pt,{
      if hd.numbering!=none {
        context { numbering(hd.numbering,..counter(heading).at(hd.location()));h(1em) }
      }
      hd.body
    })
  }
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  let cap-info(f) = if f.caption==none { (:) } else { meta.at("caption_details",default:(:)).at(plain(f.caption.body),default:(:)) }
  let more(f,label,item) = context if f.caption!=none and f.numbering!=none {
    line-text([#label#f.caption.counter.display(f.numbering)#h(1em)#item],s:9pt)
  }
  let limit(it,w,h:none) = layout(area => {
    let size = measure(it,width:area.width)
    let wr = w/calc.max(1pt,size.width)
    let factor = calc.min(1,wr,if h==none{1}else{h/calc.max(1pt,size.height)})
    if factor < 1 {align(center,scale(x:100%*factor,y:100%*factor,reflow:true,box(width:area.width,it)))}else{it}
  })
  show figure.where(kind:image): f => {
    let manual = cap-info(f)
    let half = f.caption!=none and plain(f.caption.body) in split(get("half_width_figures"))
    let full = f.caption!=none and plain(f.caption.body) in split(get("full_width_figures"))
    show grid:g=>{
      show regex("^\\([a-z]\\)"): a=>upper(a.text.slice(1,2))
      show block.where(above:.35em): a=>block(above:4pt,text(size:7.5pt,a.body));g
    }
    let content = {
      show block.where(above:.35em):b=>if b.body.func()==align{b}else if manual.at("caption_en",default:"")==""{more(f,"Fig.",b.body)}
      if half {
        show image: it=>limit(it,50mm,h:80mm)
        f
      } else if full {
        show image: it=>limit(it,150mm)
        f
      } else {f}
    }
    if manual.len()==0 { content } else {
      block(breakable:true,{
        content
        if manual.at("note",default:"")!="" {line-text(manual.note,s:7.5pt)}
        if manual.at("caption_en",default:"")!="" {more(f,"Fig.",manual.caption_en)}
        if manual.at("note_en",default:"")!="" {line-text(manual.note_en,s:7.5pt)}
      })
    }
  }
  show figure.where(kind:table): f => {
    let children = f.body.at("children",default:())
    let manual = cap-info(f)
    let native = f.caption!=none and children.len()==2 and children.first().func()==table
    if native or manual.len()>0 {
      block(breakable:true,{
        if f.caption!=none{f.caption}
        if native {
          { show block.where(above:.35em):b=>if b.body.func()!=align{more(f,"Table ",b.body)};children.last() }
        } else if manual.at("caption_en",default:"")!="" {more(f,"Table ",manual.caption_en)}
        if native {children.first()} else {f.body}
        if manual.at("note",default:"")!="" {line-text(manual.note,s:7.5pt)}
        if native { {show block.where(above:.35em):b=>if b.body.func()==align{b};children.last()} }
        if manual.at("note_en",default:"")!="" {line-text(manual.note_en,s:7.5pt)}
      })
    }else{f}
  }
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt,justify:false)
  show table: t=>{
    let first=t.children.first(default:none)
    if first!=none and first.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.8pt),..first.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.75pt)
  let contact = authors.find(a=>a.at("corresponding",default:false))
  let email = if contact==none{""}else{contact.at("email",default:"")}
  let dates = (if get("received")!=""{get("received")+"收稿"}else{""},if get("accepted")!=""{get("accepted")+"接受"}else{""}).filter(x=>x!="")
  let funds = if blind { () } else { (get("funding"),get("funding_en")).filter(x=>x!="") }
  let contacts = if blind { () } else { (get("contact_address"),get("contact_phone")).filter(x=>x!="") }
  if dates.len()+funds.len()+contacts.len()>0 or email!="" or (not blind and has("author-contact")) {
    place(bottom+left,float:true,clearance:7pt,block(width:100%,{
      set text(size:7.5pt)
      set par(first-line-indent:0pt,justify:false,leading:3.75pt,spacing:3.75pt)
      line(length:125pt,stroke:.45pt)
      if dates.len()>0{par(dates.join("；"))}
      if funds.len()>0{par(funds.join(" "))}
      if email!=""{par([#text("*")E-mail: #link("mailto:"+email,email)])}
      if contacts.len()>0{par(contacts.join("；"))}
      if not blind and has("author-contact"){slots.at("author-contact")}
    }))
  }
  v(13pt)
  if get("doi")!=""{line-text([DOI:#h(.3em)#get("doi")],adj:right,s:7.5pt,font:sans)}
  line-text(meta.title,s:16pt,font:sans,target:24pt,above:3.55pt,below:3.55pt)
  people()
  let labeled(tag,body,s,font:serif,ind:0pt,left-inset:0pt,right-inset:0pt) = pad(left:left-inset,right:right-inset,block({
    set text(size:s,font:font)
    let gap=calc.max(2pt,1.5*s - s)
    set par(first-line-indent:ind,leading:gap,spacing:gap)
    [#strong(tag)#h(.8em)#body]
  }))
  if has("abstract"){labeled([摘　要],slots.abstract,9pt,left-inset:21pt,right-inset:25.3pt)}
  if meta.keywords_list.len()>0{labeled([关键词],meta.keywords_list.join("；"),9pt,left-inset:18pt,right-inset:25.3pt)}
  {
    show heading.where(depth:1):h=>if h.body in ([引言],[前言],[Introduction]){
      h.body;context counter(heading).update(0)
    }else{h}
    slots.body
  }
  if not blind and has("acknowledgements"){labeled([致谢],slots.acknowledgements,10.5pt,font:fs,ind:21pt)}
  if slots.at("bibliography",default:none) not in (none,[]) {
    heading(numbering:none,[References])
    show link:it=>it.body
    show block:b=>[#linebreak()#b.body]
    render-bib(slots.bibliography,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:21pt)
  }
  if has("appendix"){set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}
  if get("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(10.5pt)
    pad(left:21pt,{
      if get("title_en")!=""{line-text(strong(get("title_en")),s:14pt,target:21pt)}
      people(english:true)
      if has("abstract-en"){labeled([Abstract],slots.at("abstract-en"),10.5pt)}
      if meta.keywords_en_list.len()>0{labeled([Keywords],meta.keywords_en_list.join("; "),10.5pt)}
      let edates = (if get("received")!=""{"Received "+get("received")}else{""},if get("accepted")!=""{"accepted "+get("accepted")}else{""}).filter(x=>x!="")
      if edates.len()>0{line-text([(#edates.join("; "))],s:9pt,adj:right)}
      if not blind and get("funding_en")!=""{line-text(get("funding_en"),s:9pt,adj:left)}
    })
  }
}
