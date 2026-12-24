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
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,x:31.75mm),
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let row(c,fs:12pt,pitch:18pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  if named and authors.len()>0{
    row([作者信息],fs:18pt,pitch:25pt,font:zh-strong,weight:"bold",where:center)
    v(12pt)
    row(meta.title,fs:14pt,pitch:20pt,where:center)
    for a in authors{
      row([姓名：#a.name])
      let au=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if au.len()>0{row([单位：#au.join("；")])}
      if has(a.at("email",default:none)){row([电子信箱：#a.email])}
    }
    if has(g("author_bio")){row([作者简介：#g("author_bio")])}
    if has(g("contact")){row([联系信息：#g("contact")])}
    if has(g("funding")){row([基金项目：#g("funding")])}
    pagebreak()
  }
  row([#meta.title#if named and has(g("funding")){super[\*]}],
    fs:22pt,pitch:30pt,font:zh-serif,where:center)
  if has(g("subtitle")){row([——#g("subtitle")],fs:16pt,pitch:22pt,where:center)}
  if authors.len()>0{
    v(8pt)
    row(authors.map(a=>a.name).join("　"),font:zh-kai,fs:14pt,pitch:20pt,where:center)
  }
  v(8pt)
  if has(s("abstract")){row([#text(font:zh-strong)[内容提要：]#s("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("　")],fs:11pt)}
  if named and (has(g("funding")) or authors.len()>0){
    place(bottom,float:true,clearance:12pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      if authors.len()>0{
        let bios=authors.map(a=>[
          #a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).filter(has).dedup().join("；")]}
        ]).join("。")
        row([［作者简介］ #if has(g("author_bio")){g("author_bio")}else{bios}],fs:9pt,pitch:14pt)
      }
      if has(g("funding")){row([\* #g("funding")],fs:9pt,pitch:14pt)}
    }))
  }
  v(12pt)
  let hnum(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n．]}
    else{[（#n）]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:x=>if x.level>=3{
    set text(font:zh-serif,size:12pt,weight:"regular")
    context [#h(2em)#if x.numbering!=none{numbering(x.numbering,..counter(heading).at(x.location()))}#x.body。]
  }else{
    block(width:100%,sticky:true,above:6pt,below:6pt,{
      set par(first-line-indent:0pt)
      if x.level==1{align(center,text(font:zh-strong,size:12pt,x))}
      else{align(left,block(inset:(left:2em),text(font:zh-strong,size:12pt,x)))}
    })
  }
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
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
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
    if t.func()!=table or f.caption==none{f}else{
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      if head.func()!=table.header{f}else{
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let start=label("rceh-table-"+str(no)+"-"+str(f.location().page()))
        args.insert("stroke",(x,y)=>(
          top:.35pt,bottom:.35pt,left:if x>0{.35pt}else{none},right:none))
        let continued=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,context{
          let first=query(start).at(0,default:none)
          if first!=none and here().page()>first.location().page(){
            block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,
              align(left,text(font:zh-strong,size:10.5pt)[续表 #no])))
          }
        })
        block(width:100%,breakable:true,{
          [#metadata(none)#start]
          block(sticky:true,align(center,f.caption))
          v(5pt,weak:true)
          table(..args,table.header(repeat:true,continued,..head.children),..cells.slice(1))
          parts.slice(1).join()
        })
      }
    }
  }
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let flow(body)={
    let ns=body.fields().at("children",default:(body,))
    let run=()
    let flush-run(xs)=if xs.len()>0{block(width:100%,{set par(first-line-indent:0pt);xs.join()})}
    for n in ns{
      if n.func()==heading and n.depth>=3{
        flush-run(run)
        run=(n,)
      }else if run.len()>0{
        if n.func() in (heading,figure,table,math.equation,block,v,align,raw,list,enum,terms,quote) or (n.func()==parbreak().func() and run.len()>1){
          flush-run(run)
          run=()
          n
        }else if run.len()==1 and n.func() in (parbreak().func(),[ ].func()){
        }else{run.push(n)}
      }else{n}
    }
    flush-run(run)
  }
  flow(notes(s("body")))
  if has(s("appendix")){heading(numbering:none)[附录];flow(notes(s("appendix")))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  // Sources are native footnotes. Do not duplicate the generated bibliography.
  if has(s("bib_manual")){
    heading(numbering:none)[补充文献]
    s("bib_manual")
  }
  if has(g("title_en")) or (has(s("abstract-en"))){
    v(14pt)
    if has(g("title_en")){
      row(g("title_en"),font:latin-serif,fs:14pt,pitch:20pt,weight:"bold",where:center)
    }
    let english-names=authors.filter(a=>has(a.at("name_en",default:none)))
    if english-names.len()>0{
      row(english-names.map(a=>a.name_en).join(", "),font:latin-serif,where:center)
    }
    if has(s("abstract-en")){
      row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:11pt)
    }
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords:] #meta.keywords_en_list.join(", ")],font:latin-serif,fs:11pt)
    }
  }

}
