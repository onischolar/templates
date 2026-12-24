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
    let n=if en{a.name_en}else{a.name}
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
  let frame=(paper:"a4",margin:(x:66.65pt,top:85.05pt,bottom:70.9pt),header:context{
    if counter(page).get().first()==1{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      block(width:100%,{
        align(center,[水　　利　　学　　报])
        v(6pt)
        grid(columns:(1fr,1.5fr,1fr),align:(left,center,right),
          if p(get("year")) and p(get("month")){[#get("year")年#get("month")月]}else{[]},
          text(font:latin-serif)[SHUILI　XUEBAO],
          if p(get("volume")) and p(get("issue")){[第#get("volume")卷　第#get("issue")期]}else{[]})
        v(3pt);line(length:100%,stroke:1pt)
      })
    }
  },header-ascent:5pt,footer:context{
    set text(font:zh-serif,size:10.5pt)
    set par(first-line-indent:0pt)
    let n=calc.max(1,get("page_start"))+counter(page).get().first()-1
    align(if calc.rem(n,2)==0{left}else{right},[— #n —])
  },footer-descent:15pt)
  set page(..frame)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(gap:3pt,clearance:12pt)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if p(get("article_number")){full([#strong[文章编号：]#get("article_number")],size:9pt,pitch:15.6pt,below:15.6pt)}
  full(meta.title,font:zh-sans,size:16pt,pitch:23.4pt,where:center,above:15.6pt,below:15.6pt,sticky:true)
  if au.len()>0{full(au.map(a=>author(a)).join("，"),font:zh-fangsong,size:12pt,pitch:15.6pt,where:center,below:7pt,sticky:true)}
  if units.len()>0{full([(#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；"))],size:7.5pt,pitch:12pt,where:center,below:15.6pt,sticky:true)}
  block(width:100%,inset:(x:9pt),{
    if p(slot("abstract")){full([#text(font:zh-sans)[摘要：]#slot("abstract")],size:9pt,pitch:15.6pt)}
    if meta.keywords_list.len()>0{full([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:15.6pt)}
    let cols=(("中图分类号：","clc"),("文献标识码：","document_code"),("doi：","doi")).filter(((l,k))=>p(get(k)))
    if cols.len()>0{grid(columns:cols.map(_=>1fr),column-gutter:6pt,align:left,..cols.map(((l,k))=>text(size:9pt,[#text(font:zh-sans,l)#get(k)])))}
  })
  let notes=block(width:100%,inset:(x:15pt),{
    set text(font:zh-serif,size:7.5pt)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
    if p(get("received")) or p(get("online_date")){[#if p(get("received")){[收稿日期：#get("received")]}#if p(get("online_date")){[；网络首发日期：#get("online_date")]}];linebreak()}
    if p(get("online_url")){[网络首发地址：#get("online_url")];linebreak()}
    if named and p(get("funding")){[基金项目：#get("funding")];linebreak()}
    if named and p(get("author_bio")){[作者简介：#get("author_bio")];linebreak()}
    if named and p(get("correspondence")){[通信作者：#get("correspondence")]}
  })
  context{
    if ("received","online_date","online_url").any(k=>p(get(k))) or (named and ("funding","author_bio","correspondence").any(k=>p(get(k)))){
      if measure(notes,width:461.98pt).height < 345pt{
        place(bottom,float:true,clearance:12pt,block(width:100%,{line(length:35%,stroke:.5pt);notes}))
      }else{notes}
    }
  }
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:5.1pt,below:5.1pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:12pt)
  show heading.where(level:1):set block(above:15.6pt,below:15.6pt)
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt,weight:"regular")
  let run-in(body)={
    let seq=body.fields().at("children",default:(body,))
    let i=0
    while i < seq.len(){
      let x=seq.at(i)
      if x.func()==heading and x.at("depth",default:0) in (2,3){
        let j=i + 1
        while j < seq.len() and seq.at(j).func() in (parbreak,[ ].func(),metadata){j+=1}
        let z=seq.at(j,default:none)
        if z==none or z.func() in (heading,figure,list,enum,block,math.equation){x;i+=1}
        else{
          let end=j
          while end < seq.len() and not (seq.at(end).func() in (parbreak,heading,figure,list,enum,block,math.equation)){end+=1}
          box(width:0pt,height:0pt,hide(x))
          for anchor in seq.slice(i + 1,j).filter(v=>v.func()==metadata){anchor}
          context par(first-line-indent:0pt,[#text(font:if x.depth==2{zh-sans}else{zh-kai})[#numbering("1.1",..counter(heading).get())#h(.65em)#x.body]#h(1em)#seq.slice(j,end).join()])
          i=end
        }
      }else{x;i+=1}
    }
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:7.5pt,weight:"regular")
  show figure.caption.where(kind:table):set text(font:zh-serif,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
    show grid:g=>block(breakable:false,sticky:true,g)
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2{
      f
    }else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{text(size:7.5pt,b)};tail}
      set block(above:8pt,below:8pt)
      align(center,panel)
      v(4pt)
      f.caption
      if eng!=[]{full(eng,font:latin-serif,size:7.5pt,pitch:11.5pt,where:center)}
      note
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
      let note={show block:b=>if b.body.func()==align{text(size:7.5pt,b)};tail}
      let head=block(width:100%,sticky:true,above:7pt,below:5pt,{f.caption;if eng!=[]{full(eng,font:latin-serif,size:7.5pt,pitch:11.5pt,where:center)}})
      show block:set block(breakable:true)
      head
      t
      note
      v(7pt)
    }
  }
  set table(align:left+top,inset:(x:2.3pt,y:2pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:end)
  run-in(slot("body"))
  if p(slot("appendix")){heading(numbering:none)[附录];run-in(slot("appendix"))}
  if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  let manual=slots.at("bib_manual",default:none)
  if p(manual) or slots.bib_entries.len()>0{
    block(width:100%,sticky:true,above:8pt,below:15.75pt,align(left,text(font:zh-sans,size:10.5pt)[参 考 文 献：]))
    let tr=(:)
    if p(get("translated_refs")){for ln in get("translated_refs").split("\n"){let v=ln.split("=");if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}}}
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
    if p(manual){set par(hanging-indent:20pt);render-bib(manual,size:9pt,leading:6.6pt,entry-spacing:6.6pt)}
    for e in slots.bib_entries{
      grid(columns:(2.4em,1fr),column-gutter:.3em,align:left+top,
        if e.label!=none{e.label}else{[]},{
          [#par([#e.body#if e.lang=="zh" and p(tr.at(e.key,default:none)){[ #text(font:latin-serif,tr.at(e.key))] }])#if e.target!=none{label(e.target)}]
        })
    }
  }


  if p(get("title_en")) or p(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    v(12pt)
    if p(get("title_en")){full(get("title_en"),font:latin-serif,size:12pt,pitch:15.6pt,where:center,weight:"bold",below:12pt,sticky:true)}
    let ena=au.filter(a=>p(a.at("name_en",default:none)))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join("　"),font:latin-serif,size:10.5pt,pitch:15.6pt,where:center,below:6pt,sticky:true)}
    if units.any(u=>p(en-unit(u))){full([(#units.enumerate().filter(((i,u))=>p(en-unit(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u)]).join([;#linebreak()]))],font:latin-serif,size:7.5pt,pitch:12pt,where:center,below:12pt,sticky:true)}
    if p(slot("abstract-en")){full([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:10pt,pitch:15.6pt,below:6pt,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{full([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,pitch:12.1pt,below:6pt)}
  }
  if p(get("editor")){full([（责任编辑：#get("editor")）],size:9pt,pitch:15.6pt,where:right,above:6pt)}
}
