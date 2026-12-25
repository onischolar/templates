#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%96%E7%95%8C%E7%BB%8F%E6%B5%8E%E4%B8%8E%E6%94%BF%E6%B2%BB/%E4%B8%96%E7%95%8C%E7%BB%8F%E6%B5%8E%E4%B8%8E%E6%94%BF%E6%B2%BB.csl")
  show:oni-academic-defaults
  let authors=if meta.is_blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let fmt(x,s:10.5pt,f:zh-serif,w:"regular")=text(x,font:f,size:s,weight:w)
  let plain(x)=block(width:100%,{set par(first-line-indent:0pt);x})
  let cen(x)=align(center,plain(x))
  let width=135mm
  let names=authors.map(a=>a.name).join("　")
  let hasstar=not meta.is_blind and (get("funding")!="" or "acknowledgements" in slots)
  set document(title:meta.title,author:authors.map(a=>a.name))
  let rule=block(width:100%,above:0pt,below:0pt,{line(length:100%,stroke:1.7pt);v(-4pt);line(length:100%,stroke:.35pt)})
  let running=context{
    let pg=counter(page).get().first()
    if pg>1{
      align(if calc.rem(pg,2)==0{right}else{left},fmt(if calc.rem(pg,2)==0{[世界经济与政治]}else{meta.title},s:10.3pt,f:zh-kai))
      rule
    }
  }
  let folio=context align(if calc.rem(counter(page).get().first(),2)==0{left}else{right},fmt([·#counter(page).display()·],s:9pt,f:latin-serif))
  set page(width:185mm,height:260mm,margin:(x:25mm,top:30mm,bottom:28mm),
    numbering:none,header:running,header-ascent:7mm,footer:folio,footer-descent:11mm)
  set text(font:zh-serif+latin-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  let hnum(..n)={
    let a=n.pos();let i=a.last()
    if a.len()==1{[#numbering("一",i)、]}else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i. ]}else{[（#i）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context{
    let l=h.level
    let b=if h.numbering==none{[]}else{hnum(..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if l==1{19pt}else{8pt},below:if l==1{16pt}else{8pt},
      if l==1{cen(fmt([#b#h.body],s:14pt,f:zh-kai,w:"bold"))}
      else{plain(pad(left:2em,fmt([#b#h.body],f:if l==2{zh-sans}else{zh-serif})))})
  }
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else{str(n)}
  let restart(n)=context{
    let notes=query(footnote)
    let current=notes.at(n - 1,default:none)
    if current==none{circ(n)}else{
      let p=current.location().page()
      let count=notes.slice(0,n).filter(x=>x.location().page()==p).len()
      circ(calc.max(1,count - (if hasstar and notes.first().location().page()==p{1}else{0})))
    }
  }
  set footnote(numbering:restart)
  set footnote.entry(gap:3pt,indent:1em,clearance:8pt,separator:line(length:37mm,stroke:.4pt))
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    let n=counter(footnote).at(loc).first()
    let mark=if hasstar and n==1{text("*")}else{restart(n)}
    set text(font:zh-serif+latin-serif,size:8pt)
    set par(first-line-indent:2em,leading:4pt,spacing:4pt)
    block([#link(loc,mark)#h(1em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if not other-style and (b.func()==link and b.dest in native) {flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  let note={
    if get("funding")!=""{get("funding")}
    if "acknowledgements" in slots{if get("funding")!=""{linebreak()};slots.acknowledgements}
  }
  rule
  v(28pt)
  cen([#fmt(meta.title,s:29.7pt,f:zh-kai,w:"bold")#if hasstar and get("subtitle")==""{footnote(numbering:_=>"*",note)}])
  if get("subtitle")!=""{
    v(9pt)
    cen([#fmt([——#get("subtitle")],s:16pt,f:zh-kai)#if hasstar{footnote(numbering:_=>"*",note)}])
  }
  if authors.len()>0{v(23pt);cen(fmt(names,s:14pt,f:zh-kai))}
  v(17pt)
  let postal=get("postal_codes").replace("；",";").split(";")
  let author-details=authors.enumerate().map(((i,a))=>{
    let unit=a.affiliation_list.map(u=>u.name).dedup().join("；")
    let zip=postal.at(i,default:"")
    [#a.name#if unit not in (none,""){[，#unit]}#if zip!=""{[（邮编：#zip）]}]
  }).join("；")
  if "abstract" in slots or meta.keywords_list.len()>0 or authors.len()>0{
    block(width:100%,{
      set text(font:zh-kai+latin-serif,size:10.5pt)
      set par(first-line-indent:(amount:2em,all:true),leading:5.3pt,spacing:5.3pt)
      let label(x)=text(font:zh-sans,weight:"bold",x)
      if "abstract" in slots{[#label([【内容提要】])　#slots.abstract]}
      if meta.keywords_list.len()>0{par([#label([【关键词】])　#meta.keywords_list.join("；")])}
      if authors.len()>0{par([#label([【作者简介】])　#author-details#if get("author_bio")!=""{[，#get("author_bio")]}])}
      if get("classification")!="" or get("document_code")!=""{
        par([#if get("classification")!=""{[#label([【中图分类号】])　#get("classification")]}#if get("document_code")!=""{[　#label([【文献标识码】])　#get("document_code")]}])
      }
    })
  }
  // Full papers in the 2026 issue use the title and summary as a first page;
  // a minimal draft without a summary remains in normal flow.
  if "abstract" in slots{pagebreak(weak:true)}else{v(12pt)}
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.where(kind:image):f=>{
    show figure.caption:c=>cen(fmt(c,s:10.5pt,f:zh-serif,w:"regular"))
    f
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>context{
    set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:3pt,y:2.5pt),stroke:.4pt)
    show table:set text(size:8.8pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    show figure.caption:c=>block(width:100%,sticky:true,above:0pt,below:0pt,cen(fmt(c,s:10.5pt,f:zh-sans,w:"bold")))
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      let hd=t.children.at(0,default:none)
      if hd==none or hd.func()!=table.header{block(above:12pt,below:12pt,breakable:true,f)}else{
        let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let fields=t.fields()
        let cells=fields.remove("children")
        fields.insert("stroke",.4pt)
        if t.columns.all(x=>x==auto){fields.insert("columns",(1fr,)*t.columns.len())}
        let title-row=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:left+top,
          context{
            if here().page()>f.location().page(){
              block(width:100%,above:0pt,below:0pt,{align(left,fmt([续表 #n],s:9pt,f:zh-sans,w:"bold"));v(5pt,weak:false)})
            }
          }
        )
        let native=table(..fields,table.header(title-row,..hd.children),..cells.slice(1))
        let tail=bits.slice(1).join()
        let translation={
          show block:b=>if b.body.func()!=align{align(center,b.body)}
          tail
        }
        let notes={
          show block:b=>if b.body.func()==align{b}
          tail
        }
        block(width:100%,above:12pt,below:12pt,breakable:measure(t,width:width).height>140pt,{
          block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption;translation})
          native
          notes
        })
      }
    }
  }
  notes(slots.body)
  if "appendix" in slots{
    v(10pt)
    cen(fmt([附录],s:14pt,f:zh-kai,w:"bold"))
    notes(slots.appendix)
  }
  if other-style and slots.bib_entries.len() > 0 {
    parbreak()
    slots.bibliography
  }
  if "abstract-en" in slots or get("title_en")!=""{
    let full-en="abstract-en" in slots or meta.keywords_en_list.len()>0
    v(if full-en{16pt}else{3pt})
    if get("title_en")!=""{block(width:100%,sticky:full-en,below:if full-en{6pt}else{0pt},cen(fmt(get("title_en"),s:12pt,f:latin-serif,w:"bold")))}
    if authors.any(a=>a.at("name_en",default:"")!=""){block(width:100%,sticky:true,below:6pt,cen(fmt(authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="").join(", "),s:11pt,f:latin-serif)))}
    set text(font:latin-serif,size:11pt,lang:"en")
    set par(first-line-indent:(amount:2em,all:true),leading:6.4pt,spacing:6.4pt)
    if "abstract-en" in slots{[#strong[【Abstract】] #slots.at("abstract-en")]}
    if meta.keywords_en_list.len()>0{par([#strong[【Keywords】] #meta.keywords_en_list.join("; ")])}
    if authors.len()>0 and get("author_bio_en")!=""{par([#strong[【Authors】] #get("author_bio_en")])}
  }
}
