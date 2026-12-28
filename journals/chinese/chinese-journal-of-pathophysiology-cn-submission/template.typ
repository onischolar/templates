#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:72pt),numbering:none)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:15.6pt,spacing:15.6pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let show-identity=not blind and (authors.len()>0 or (g("funding"),g("author_bio"),g("corresponding_bio")).any(ok))
  let title-page()={
    row([#meta.title#if not blind and ok(g("funding")){super(text("*"))}],fs:12pt,pitch:27.6pt,font:zh-strong,weight:"bold",at:center,below:12pt)
    row(names(),fs:12pt,pitch:27.6pt,font:zh-serif,at:center)
    row(addresses(),fs:12pt,pitch:27.6pt,font:zh-serif,at:center)
    row(g("title_en"),fs:12pt,pitch:27.6pt,font:latin-serif,weight:"bold",at:center,above:12pt)
    row(names(en:true),fs:12pt,pitch:27.6pt,font:latin-serif,at:center)
    row(addresses(en:true),fs:12pt,pitch:27.6pt,font:latin-serif,style:"italic",at:center)
    if not blind{
      for (k,n) in (("author_bio","第一作者信息："),("corresponding_bio","通讯作者：")){
        if ok(g(k)){row([#n#g(k)],fs:12pt,pitch:27.6pt)}
      }
    }
  }
  let abstracts()={
    if g("article_type")!="review"{
      if ok(sl("abstract")){row([#strong[摘要：]#sl("abstract")],fs:12pt,pitch:27.6pt)}
    }
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:12pt,pitch:27.6pt)}
    if ok(g("classification")){row([#strong[中图分类号：]#g("classification")],fs:12pt,pitch:27.6pt)}
    if ok(sl("abstract-en")){row([#strong[ABSTRACT: ]#sl("abstract-en")],fs:12pt,pitch:27.6pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[KEY WORDS: ]#meta.keywords_en_list.join("; ")],fs:12pt,pitch:27.6pt,font:latin-serif)}
  }
  let body=sl("body")
  // Major article sections are headings, decimal numbering for subsections.
  let hs=body.at("children",default:(body,)).filter(x=>x.func()==heading)
  let h0=hs.at(0,default:none)
  let intro=h0!=none and h0.depth==1 and h0.body in ([前言],[引言],[Introduction]) and (hs.len()==1 or hs.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>{
    let p=ns.pos()
    if p.len()==1 and p.first()==1{[]}
    else{p.enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}
  }}else{"1.1"})
  show heading:hd=>context{
    if intro and hd.depth==1 and counter(heading).at(hd.location()).first()==1{[]}
    else if hd.depth==1{
      block(sticky:true,above:12pt,below:12pt,[#if hd.numbering!=none{numbering(hd.numbering,..counter(heading).at(hd.location()))}#h(.7em)#hd.body])
    }else{
      [#h(-24pt)#if hd.numbering!=none{numbering(hd.numbering,..counter(heading).at(hd.location()))}#h(.7em)#hd.body#h(1em)]
    }
  }
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show heading.where(level:1):set block(sticky:true,above:12pt,below:12pt)
  show heading.where(level:1):set align(left)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:12pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-serif,size:10.5pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:latin-serif,size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>block(breakable:true,stroke:(bottom:.8pt),t)
  let mark=<cjpp-endmatter-start>
  let dest=<cjpp-endmatter-target>
  let moving(f)=f.kind in (table,image)
  let num(f)={
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    if f.numbering=="1" or f.numbering==none{n}
    else{numbering("A",calc.max(1,counter(heading).at(f.location()).first()))+str(n)}
  }
  let caption-text(f)=[#if f.kind==table{[表]}else{[图]}#num(f)#if f.caption!=none{h(.6em);f.caption.body}]
  show ref:r=>context{
    if r.element!=none and r.element.func()==figure and moving(r.element){
      let found=query(dest).find(x=>x.value==r.element.location())
      if found!=none{link(found.location(),[#if r.element.kind==table{[表]}else{[图]} #num(r.element)])}else{r}
    }else{r}
  }
  let end-figure(f)={
    [#metadata(f.location())#dest]
    let children=f.body.at("children",default:(f.body,))
    let trailing=children.len()==2 and children.first().func() in (image,table,grid,align) and children.last().func()==(context []).func()
    let core=if trailing{children.first()}else{f.body}
    let addon=if trailing{{
      set figure.caption(position:top)
      children.last()
    }}else{[]}
    let en-title(x)={
      show block:z=>if z.body.func()!=align{[#if f.kind==image{[Figure]}else{[Table]} #num(f) #z.body]}
      x
    }
    let notes-only(x)={
      show block:z=>if z.body.func()==align{z}
      x
    }
    if f.kind==table{
      block(width:100%,sticky:true,above:12pt,below:6pt,{row(caption-text(f),fs:12pt,pitch:27.6pt,at:center);row(en-title(addon),fs:12pt,pitch:27.6pt,font:latin-serif,at:center)})
      block(width:100%,breakable:true,core)
      notes-only(addon)
    }else{
      block(width:100%,{
        align(center,core)
        row(en-title(addon),fs:12pt,pitch:27.6pt,font:latin-serif,at:center)
        notes-only(addon)
        row(caption-text(f),fs:12pt,pitch:27.6pt,at:center)
      })
    }
  }
  let has-abstract=ok(sl("abstract")) or ok(sl("abstract-en"))
  // Title and abstracts do not consume visible body page numbers.
  if not blind and ok(g("funding")){place(bottom,float:true,clearance:12pt,row([#text("*") #strong[基金项目：]#g("funding")],fs:12pt,pitch:27.6pt))}
  title-page()
  if has-abstract{
    pagebreak(weak:true)
    abstracts()
  }
  pagebreak(weak:true)
  counter(page).update(1)
  set page(numbering:"1",number-align:center)
  {
    show figure:f=>if moving(f){pdf.artifact([#metadata(none)])}else{f}
    oni-run-in-headings(body,levels:(2,3))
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
        oni-run-in-headings(appendix-content,levels:(2,3))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  }
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],fs:12pt,pitch:27.6pt)}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献],fs:12pt,pitch:27.6pt,weight:"bold",at:center,above:12pt))
    let manual=slots.at("bib_manual",default:none)
    if ok(manual){render-bib(manual,size:12pt,leading:15.6pt,hanging-indent:18pt)}
    let translations=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    let entries=slots.bib_entries.map(e=>{
      let tr=translations.find(x=>x.first()==e.key)
      if e.lang=="zh" and tr!=none{e.insert("body",[#e.body#linebreak()#text(tr.last(),font:latin-serif)])}
      e
    })
    set text(font:zh-serif,size:12pt)
    oni-bib-default(entries:entries,leading:15.6pt)
  }
  {
    show figure:f=>if moving(f){pdf.artifact([#metadata(none)])}else{f}
    sl("figures")
    sl("tables")
  }
  [#metadata(none)#mark]
  context{
    let before=query(mark).first().location()
    let ordered=query(selector(figure).before(before)).filter(moving)
    for f in ordered.filter(f=>f.kind==image){
      pagebreak(weak:true)
      end-figure(f)
    }
    for (i,f) in ordered.filter(f=>f.kind==table).enumerate(){
      if i==0{pagebreak(weak:true)}
      end-figure(f)
    }
  }
}
