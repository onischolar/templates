#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let p(x)=x not in (none,[],[ ],"")
  let get(k)=meta.at(k,default:none)
  let slot(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let en-unit(u)={
    let hit=raw.find(a=>a.name==u and p(a.at("name_en",default:none)))
    if hit!=none{hit.name_en}
  }
  let ca=au.filter(a=>a.at("corresponding",default:false))
  
  let author(a,en:false)={
    let n=if en{a.name_en}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>x==y)+1))
    let star=""
    [#n#if p(star) or (units.len()>1 and ids.len()>0){super((if units.len()>1{ids.join(",")}else{""})+star)}]
  }
  let full(w,font:zh-serif,size:10.5pt,pitch:15.6pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,w)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  let head-title=meta.title
  let vol=if p(get("volume")) and p(get("issue")){[第#get("volume")卷　第#get("issue")期]}else{[]}
  let vol-en=if p(get("volume")) and p(get("issue")){[Vol.#get("volume") No.#get("issue")]}else{[]}
  let date=if p(get("year")) and p(get("month")){[#get("year")年#get("month")月]}else{[]}
  let date-en=if p(get("year")) and p(get("month_en")){[#get("month_en"), #get("year")]}else{[]}
  let frame=(paper:"a4",margin:(x:55.3pt,top:60.95pt,bottom:60.95pt),header:context{
    set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    let n=counter(page).get().first()
    if n==1{
      move(dy:-5.5pt,block(width:100%,{
        grid(columns:(1fr,2.6fr,1fr),align:(left,center,right),text(size:7.5pt,vol),text(size:10.5pt)[机 械 工 程 学 报],text(font:latin-serif,vol-en))
        v(6.6pt)
        grid(columns:(1fr,2.6fr,1fr),align:(left,center,right),text(size:7.5pt,date),text(font:latin-serif,size:10.5pt)[JOURNAL OF MECHANICAL ENGINEERING],text(font:latin-serif,date-en))
        v(5pt)
        line(length:100%,stroke:.75pt)
      }))
    }else{
      if calc.rem(n,2)==0{
        grid(columns:(1fr,2.6fr,1fr),align:(left,center,right),[•#n•],[机 械 工 程 学 报],if p(get("year")){[#get("year")年]}else{[]})
      }else{
        let prefix=if named and au.len()>0{[#au.first().name#if au.len()>1{[等]}.　]}else{[]}
        let chars=head-title.clusters()
        let count=calc.min(chars.len(),26)
        let candidate(k)=[#prefix#chars.slice(0,k).join()#if k < chars.len(){[…]}]
        while count>1 and measure(candidate(count)).width>286pt{count -= 1}
        grid(columns:(1fr,3fr,1fr),align:(left,center,right),vol,candidate(count),[•#n•])
      }
      v(3pt)
      if calc.rem(n,2)==0{move(dy:.2pt,line(length:100%,stroke:.75pt))}else{move(dy:-.8pt,line(length:100%,stroke:.75pt))}
    }
  },header-ascent:2pt,footer:none)
  set page(..frame,columns:2)
  set columns(gutter:21.2pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:12pt)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  
  let front=block(width:100%,{
    if p(get("doi")){full([DOI：#get("doi")],font:latin-serif,size:10.5pt,pitch:15.75pt,above:21pt,below:32pt)}
    full([#meta.title#if named and p(get("funding")){super[\*]}],font:zh-sans,size:22pt,pitch:26pt,where:center,below:15.65pt)
    if au.len()>0{full(au.map(a=>author(a)).join("　"),font:zh-fangsong,size:14pt,pitch:19pt,where:center,below:6pt)}
    if units.len()>0{full([(#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join([；#linebreak()]))],size:10.5pt,pitch:16pt,where:center,below:15.65pt)}
    if p(slot("abstract")){full([#text(font:zh-sans)[摘要：]#slot("abstract")],size:9pt,pitch:14.5pt,below:6pt)}
    if meta.keywords_list.len()>0{full([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:16pt)}
    if p(get("clc")){full([#text(font:zh-sans)[中图分类号：]#text(font:latin-serif,get("clc"))],size:9pt,pitch:16pt)}
    if p(get("title_en")){full(get("title_en"),font:latin-serif,size:15pt,pitch:19pt,where:center,weight:"bold",above:16pt,below:9pt)}
    let ena=au.filter(a=>p(a.at("name_en",default:none)))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join("　"),font:latin-serif,size:12pt,pitch:17pt,where:center,below:3pt)}
    if units.any(u=>p(en-unit(u))){full([(#units.enumerate().filter(((i,u))=>p(en-unit(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u)]).join([;#linebreak()]))],font:latin-serif,size:10.5pt,pitch:16pt,where:center,below:12pt)}
    if p(slot("abstract-en")){full([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:9pt,pitch:14.5pt,below:3pt)}
    if meta.keywords_en_list.len()>0{full([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:14.5pt)}
  })
  let notes=block(width:100%,{
    let dates=(("received","收到初稿"),("revised","收到修改稿")).filter(((k,s))=>p(get(k)))
    if (named and p(get("funding"))) or dates.len()>0{
      full([#if named and p(get("funding")){[\* #get("funding")。]}#dates.map(((k,s))=>[#get(k)#s]).join("，")],size:7.5pt,pitch:12pt)
    }
  })
  context{
    let has-notes=measure(notes,width:484.7pt).height>0pt
    if measure(front,width:484.7pt).height+measure(notes,width:484.7pt).height>680pt{
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:12pt,front)
      if has-notes{place(bottom,scope:"parent",float:true,clearance:12pt,block(width:100%,{line(length:35%,stroke:.5pt);notes}))}
    }
  }
  let body=slot("body")
  set heading(numbering:(..a)=>{
    let n=a.pos()
    if n.len() > 0{n.at(0)=calc.max(0,n.first() - 1)}
    if n.len() <= 2{n.map(str).join(".")}
    else if n.len()==3{[(#n.last())]}
    else if n.len()==4{numbering("①",n.last())}
    else{numbering("1",n.last())}
  })
  show heading:set block(sticky:true,above:5.5pt,below:5.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:1):set block(above:16pt,below:16pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption.where(kind:table):set text(font:zh-sans,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
    show grid: g=>block(breakable:false,sticky:true,g)
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2{
      let panel-and-title=block(width:100%,above:8pt,below:8pt,{align(center,f.body);if f.caption!=none{f.caption}})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,panel-and-title)}else{panel-and-title}
    }
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let panel-and-title=block(width:100%,above:8pt,below:8pt,{align(center,panel);v(4pt);f.caption;if eng!=[]{full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center)};note})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,panel-and-title)}else{panel-and-title}
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Table #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let head=block(width:100%,sticky:true,above:7pt,below:5pt,{f.caption;if eng!=[]{full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center)}})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))}
      else{show block:set block(breakable:true);head;t;note;v(7pt)}
    }
  }
  set table(stroke:none,align:left+top,inset:(x:2.3pt,y:2pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  body
    if p(slot("appendix")){
    let appendix-content = slot("appendix")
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
    if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  
  let manual=slots.at("bib_manual",default:none)
  if p(manual) or slots.bib_entries.len()>0{
    block(width:100%,sticky:true,above:8pt,below:15.75pt,align(center,text(font:zh-sans,size:10.5pt)[参 考 文 献]))
    let tr=(:)
    if p(get("translated_refs")){for ln in get("translated_refs").split("\n"){let v=ln.split("=");if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}}}
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:6.65pt,spacing:6.65pt)
    if p(manual){render-bib(manual,size:9pt,leading:6.65pt,entry-spacing:6.65pt)}
    for e in slots.bib_entries{
      grid(columns:(2.4em,1fr),column-gutter:.3em,align:left+top,
        if e.label!=none{e.label}else{[]},{
          [#par([#e.body#if e.lang!="en" and p(tr.at(e.key,default:none)){[ #linebreak()#text(font:latin-serif,tr.at(e.key))] }])#if e.target!=none{label(e.target)}]
        })
    }
  }
  if named and p(get("author_bio")){full([#text(font:zh-sans)[作者简介：]#get("author_bio")],size:7.5pt,pitch:13.5pt,above:14pt)}
}
