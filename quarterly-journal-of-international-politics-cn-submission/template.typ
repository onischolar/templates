#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten()
    .map(u=>u.name).filter(has).dedup()
  let aname(a)={
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and ns.len()>0{super(ns.join(","))}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:28mm,bottom:25.4mm,x:31.75mm),
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let row(c,fs:12pt,pitch:18pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  if has(s("abstract")){v(20pt)}
  row([#meta.title#if named and has(g("funding")){super[\*]}],
    fs:20pt,pitch:28pt,font:zh-serif,weight:"bold",where:center)
  if authors.len()>0{
    v(8pt)
    row(authors.map(aname).join("　"),where:center)
  }
  v(8pt)
  let front(label,content)=block(width:100%,inset:(x:12pt),{
    set text(font:zh-serif,size:11pt)
    set par(first-line-indent:0pt,justify:true,leading:6pt,spacing:6pt)
    [#text(font:zh-strong,weight:"bold")[【#label】] #content]
  })
  if has(s("abstract")){front("内容提要",s("abstract"))}
  if meta.keywords_list.len()>0{front("关键词",meta.keywords_list.join("　"))}
  if named{
    let bio=if has(g("author_bio")){g("author_bio")}else{
      authors.map(a=>[#a.name#if a.affiliation_list.len()>0{
        [，#a.affiliation_list.map(u=>u.name).filter(has).join("、")]
      }]).join("；")
    }
    if has(bio){front("作者简介",bio)}
  }
  if named{
    let contact=if has(g("contact")){g("contact")}else{
      authors.filter(a=>has(a.at("email",default:none))).map(a=>[#a.name：#a.email]).join("；")
    }
    if has(contact){row([电子邮箱：#contact],fs:10.5pt)}
  }
  if named and has(g("funding")){
    place(bottom,float:true,clearance:14pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      row([\* #g("funding")],fs:9pt,pitch:12pt)
    }))
  }
  if has(s("abstract")) or meta.keywords_list.len()>0 or authors.len()>0{pagebreak(weak:true)}
  else{v(12pt)}
  let hnum(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n. ]}
    else{[（#n）]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:set text(font:zh-serif,size:12pt)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  // Page-local circled notes in the native footnote context.
  set footnote(numbering:n=>{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{
      all.slice(0,n).filter(f=>f.location().page()==current.location().page()).len()
    }
    if i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set footnote.entry(clearance:12pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  // Note citations link to a bibliography by default. In a note-only journal
  // keep the native note marker and remove only redundant reference-list links.
  let clean(b)={
    if b.func()==footnote{clean(b.body)}
    else if b.func()==link and b.dest in targets{clean(b.body)}
    else if b.func()==[].func(){b.children.map(clean).join()}
    else if b.func()==par{par(clean(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(clean(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  show link:l=>if l.dest in targets{l.body}else{l}
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.where(kind:table):f=>context{
    let parts=f.body.at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      if head.func()!=table.header{f}else{
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let start=label("qjip-table-"+str(no)+"-"+str(f.location().page()))
        let continued=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,context{
          let first=query(start).at(0,default:none)
          if first!=none and here().page()>first.location().page(){
            block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(right,[续表])))
          }
        })
        args.insert("stroke",.45pt)
        block(width:100%,breakable:true,{
          [#metadata(none)#start]
          block(width:100%,sticky:true,align(center,f.caption))
          v(5pt,weak:true)
          table(..args,table.header(repeat:true,continued,table.hline(stroke:.45pt),
            ..head.children,table.hline(stroke:.45pt)),..cells.slice(1))
          if parts.len()>1{parts.slice(1).join()}
        })
      }
    }
  }
  show table:set text(size:10.5pt)
  set table(stroke:.45pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  notes(s("body"))
  if has(s("appendix")){heading(numbering:none)[附录];notes(s("appendix"))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  // Sources are native footnotes. Do not duplicate the generated bibliography.
  if has(s("bib_manual")){
    heading(numbering:none)[补充文献]
    s("bib_manual")
  }
}
