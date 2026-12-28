#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:15pt,font:zh-serif,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(top:108pt,bottom:63pt,x:73.7pt),header:context{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:2pt)
    let p=here().page()
    let folio=[·#counter(page).display()·]
    if p==1{
      grid(columns:(3fr,1fr),align:(left,right),
        [#text(font:zh-strong,size:12pt)[武汉大学学报（哲学社会科学版）]#linebreak()#text(font:latin-serif,size:8pt)[Wuhan University Journal (Philosophy & Social Sciences)]],folio)
    }else{
      grid(columns:(1fr,5fr,1fr),align:(left,center,right),if calc.odd(p){[]}else{folio},[武汉大学学报（哲学社会科学版）],if calc.odd(p){folio}else{[]})
    }
    line(length:100%,stroke:.5pt)
  },header-ascent:10%,footer:none,numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.8pt,spacing:5.8pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let front()={
    if ok(g("doi")){row([DOI：#g("doi")],fs:9pt,pitch:14.3pt,at:right)}
    block(width:100%,inset:(top:48pt),below:14pt,sticky:true,row(meta.title,fs:22pt,pitch:27.2pt,font:zh-serif,weight:"bold",at:center))
    row(authors.map(a=>a.name).join("　"),fs:12pt,pitch:16pt,font:zh-kai,at:center,below:16pt)
    block(width:100%,inset:(x:26.2pt,y:0pt),{
      if ok(sl("abstract")){row([#text(font:zh-strong)[摘　要]#h(1em)#sl("abstract")],fs:10.5pt,pitch:16.3pt,font:zh-fangsong)}
      if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词]#h(1em)#meta.keywords_list.join("；")],fs:10.5pt,pitch:16.3pt,font:zh-fangsong)}
      let ids=()
      if ok(g("classification")){ids.push([#text(font:zh-strong)[中图分类号]#h(.6em)#g("classification")])}
      if ok(g("document_code")){ids.push([#text(font:zh-strong)[文献标识码]#h(.6em)#g("document_code")])}
      if ok(g("article_number")){ids.push([#text(font:zh-strong)[文章编号]#h(.6em)#g("article_number")])}
      if ids.len()>0{row(ids.join(h(.7em)),fs:10.5pt,pitch:16.3pt,font:zh-fangsong)}
      if not blind and ok(g("funding")){row([#text(font:zh-strong)[基金项目]#h(1em)#g("funding")],fs:10.5pt,pitch:16.3pt,font:zh-fangsong)}
    })
    v(13pt)
  }
  let english()={
    row(g("title_en"),fs:15pt,pitch:17pt,font:latin-serif,weight:"bold",at:center,above:10pt,below:9pt)
    if not blind{
      for a in authors{
        let n=a.at("name_en",default:"")
        let u=a.affiliation_list.map(u=>u.at("name_en",default:none)).filter(ok).dedup()
        if ok(n){row([#n#if u.len()>0{[(#u.join("; "))]}],fs:10.5pt,pitch:15.6pt,font:latin-serif,at:center)}
      }
    }
    if ok(sl("abstract-en")){row([#strong[Abstract]#h(1em)#sl("abstract-en")],fs:10.5pt,pitch:16.3pt,font:latin-serif,above:10pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:16.3pt,font:latin-serif)}
    let people=authors.map(a=>{
      let u=a.affiliation_list.map(x=>x.name).filter(ok).dedup()
      [#a.name#if u.len()>0{[，#u.join("、")]}]
    }).join("；")
    if not blind and (ok(people) or ok(g("author_bio"))){
      line(length:27%,stroke:.5pt)
      row([■ 作者简介　#people#if ok(g("author_bio")){[#if ok(people){[；]}#g("author_bio")]}],fs:9pt,pitch:14.3pt)
    }
    if ok(g("editor")){row([■ 责任编辑　#g("editor")],fs:9pt,pitch:14.3pt)}
  }
  let num(..v)={
    let ns=v.pos();let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}else if ns.len()==2{"（"+numbering("一",n)+"）"}else if ns.len()==3{str(n)+"."}else{"（"+str(n)+"）"}
  }
  set heading(numbering:num)
  show heading:h1=>block(width:100%,sticky:true,above:5.8pt,below:5.8pt,{
    set text(font:zh-strong,size:if h1.level==1{13pt}else{10.5pt})
    set par(first-line-indent:0pt,leading:5.8pt,spacing:5.8pt,justify:false)
    let n=if h1.numbering==none{[]}else{context counter(heading).display(h1.numbering)}
    if h1.level==1{align(center,[#n#h(.3em)#h1.body])}else{pad(left:21pt,[#n#h(.3em)#h1.body])}
  })
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-strong,size:8.8pt)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:8.8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:2pt)),stroke:none,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table):f=>{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      block(width:100%,sticky:true,above:5.8pt,below:f.gap,f.caption)
      set align(center)
      show block:set block(breakable:true)
      t
      bits.slice(1).join()
      v(5.8pt)
    }
  }
  front()
  sl("body")
  if ok(sl("appendix")){
    let appendix-content = sl("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献],fs:10.5pt,pitch:16.3pt,font:zh-strong,at:left,above:6pt))
    render-bib(sl("bibliography"),size:9pt,leading:5.3pt,hanging-indent:18pt)
  }
  english()
}
