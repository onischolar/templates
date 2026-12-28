#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("①"))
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
  set page(width:191mm,height:266mm,margin:(top:98pt,bottom:60pt,x:65pt),header:context{
    set text(font:zh-serif,size:8.8pt)
    set par(first-line-indent:0pt,leading:2pt)
    let p=here().page()
    let folio=counter(page).display()
    if p==1{
      [#text(font:zh-serif,size:8pt)[《中国科技史杂志》]#linebreak()#text(font:latin-serif,size:8pt,style:"italic")[The Chinese Journal for the History of Science and Technology]]
    }else{
      grid(columns:(1fr,5fr,1fr),align:(left,center,right),if calc.odd(p){[]}else{folio},[中 国 科 技 史 杂 志],if calc.odd(p){folio}else{[]})
      line(length:100%,stroke:.4pt)
    }
  },header-ascent:10%,footer:none,numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.2pt,spacing:5.2pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let front()={
    row(meta.title,fs:18pt,pitch:23pt,font:zh-strong,at:center,above:30pt,below:13pt)
    row(g("subtitle"),fs:13.7pt,pitch:17pt,font:zh-strong,at:center,below:14pt)
    row(names(),fs:10.5pt,pitch:15.7pt,font:zh-kai,at:center)
    row(addresses(),fs:9pt,pitch:13.7pt,at:center,below:8pt)
    block(width:100%,inset:(x:15pt),{
      if ok(sl("abstract")){row([#text(font:zh-strong)[摘　要]#h(1em)#sl("abstract")],fs:9.7pt,pitch:14.5pt,font:zh-kai)}
      if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词]#h(1em)#meta.keywords_list.join("　")],fs:9.7pt,pitch:14.5pt,font:zh-kai)}
      if ok(g("classification")){row([#text(font:zh-strong)[中图分类号]#h(1em)#g("classification")],fs:9pt,pitch:13.7pt)}
    })
    v(8pt)
  }
  let author-notes()={
    if not blind{
      if ok(g("funding")) or ok(g("author_bio")) or ok(g("corresponding_bio")){line(length:30%,stroke:.4pt)}
      for (k,n) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者")){
        if ok(g(k)){row([#n：#g(k)],fs:8pt,pitch:12pt,font:zh-serif)}
      }
    }
  }
  let english()={
    row(g("title_en"),fs:12pt,pitch:17pt,font:latin-serif,weight:"bold",at:center,above:12pt,below:10pt)
    row(g("subtitle_en"),fs:12pt,pitch:17pt,font:latin-serif,weight:"bold",at:center,below:8pt)
    row(names(en:true),fs:10.5pt,pitch:15.7pt,font:latin-serif,at:center)
    row(addresses(en:true),fs:9.7pt,pitch:15.7pt,font:latin-serif,at:center,style:"italic",below:8pt)
    if ok(sl("abstract-en")){row([#strong[Abstract]#h(1em)#sl("abstract-en")],fs:10.5pt,pitch:15.7pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords]#h(1em)#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:15.7pt,font:latin-serif)}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:13.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.2pt,spacing:5.2pt,justify:false)
  show heading:set block(sticky:true,above:9pt,below:5.2pt)
  let foot=counter(footnote)
  let circ(n)=if n<=20{numbering("①",n)}else{str(n)}
  
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    block(width:100%,[#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.7em)#e.note.body])
  }
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],gap:3pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6.5pt,below:6.5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:8pt)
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
      block(width:100%,sticky:true,above:6.5pt,below:f.gap,f.caption)
      set align(center)
      show block:set block(breakable:true)
      t
      bits.slice(1).join()
      v(6.5pt)
    }
  }
  if ok(author-notes()){place(bottom,float:true,clearance:6pt,author-notes())}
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
  if not blind and ok(sl("acknowledgements")){row([#strong[致　谢]#h(1em)#sl("acknowledgements")],fs:10pt,pitch:15pt,font:zh-kai)}
  if slots.bib_entries.len()>0 or ok(sl("bibliography")){
    block(sticky:true,row([参　考　文　献],fs:11pt,pitch:16pt,font:zh-strong,at:center,above:9pt,below:6pt))
    let manual=slots.at("bib_manual",default:none)
    if ok(manual){render-bib(manual,size:8.8pt,leading:3.5pt)}
    let overrides=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    let items=slots.bib_entries.map(e=>{
      let o=overrides.find(x=>x.first()==e.key)
      if o!=none{
        e.insert("body",text(o.last()))
        if e.label==none{e.insert("label",[\[#e.index\]])}
      }
      e
    })
    set text(font:zh-serif,size:8.8pt)
    oni-bib-default(mode:"hanging",entries:items,hanging-indent:16pt,leading:3.5pt)
  }
  english()
}
