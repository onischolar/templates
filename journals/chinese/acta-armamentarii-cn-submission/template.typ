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
  let ca=au.filter(a=>a.at("corresponding",default:false)).slice(0,calc.min(2,au.filter(a=>a.at("corresponding",default:false)).len()))
  
  let author(a,en:false)={
    let n=if en{a.name_en}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>x==y)+1))
    let star=if a in ca{if ca.position(x=>x==a)==0{"*"}else{"**"}}else{""}
    [#n#if p(star) or (units.len()>1 and ids.len()>0){super((if units.len()>1{ids.join(",")}else{""})+star)}]
  }
  let full(w,font:zh-serif,size:10.5pt,pitch:15.6pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,w)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  let frame=(paper:"a4",margin:(x:56.7pt,top:56.7pt,bottom:56.7pt),numbering:"1",number-align:center+bottom,footer-descent:12pt)
  set page(..frame,columns:2)
  set columns(gutter:21.2pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:12pt)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  
  let front=block(width:100%,{
    full(meta.title,font:zh-sans,size:18pt,pitch:23pt,where:center,weight:"bold",below:12pt)
    if au.len()>0{full(au.map(a=>author(a)).join("，"),font:zh-serif,size:12pt,pitch:17pt,where:center,below:4pt)}
    if units.len()>0{full([(#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；"))],size:9pt,pitch:14pt,where:center,below:10pt)}
    if p(slot("abstract")){full([#text(font:zh-sans)[摘 要：]#slot("abstract")],size:9pt,pitch:14.5pt,below:4pt)}
    if meta.keywords_list.len()>0{full([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:14.5pt)}
    let info=(("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号："),("doi","DOI：")).filter(((k,s))=>p(get(k)))
    if info.len()>0{full(info.map(((k,s))=>[#text(font:zh-sans)[#s]#text(font:latin-serif,get(k))]).join("　"),size:9pt,pitch:14.5pt)}
    if p(get("title_en")){full(get("title_en"),font:latin-serif,size:14pt,pitch:18pt,where:center,weight:"bold",above:14pt,below:7pt)}
    let ena=au.filter(a=>p(a.at("name_en",default:none)))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:12pt,pitch:17pt,where:center,below:3pt)}
    if units.any(u=>p(en-unit(u))){full([(#units.enumerate().filter(((i,u))=>p(en-unit(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u)]).join("; "))],font:latin-serif,size:9pt,pitch:14pt,where:center,below:7pt)}
    if p(slot("abstract-en")){full([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:9pt,pitch:14pt,below:4pt)}
    if meta.keywords_en_list.len()>0{full([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:14.5pt)}
  })
  let notes=block(width:100%,{
    if p(get("received")){full([收稿日期：#get("received")],size:8pt,pitch:12pt)}
    if named{
      if p(get("funding")){full([基金项目：#get("funding")],size:8pt,pitch:12pt)}
      if p(get("author_bio")){full([作者简介：#get("author_bio")],size:8pt,pitch:12pt)}
      for i in range(2){
        let email=get(if i==0{"contact_1"}else{"contact_2"})
        if not p(email) and i < ca.len(){email=ca.at(i).at("email",default:none)}
        if p(email){full([#("*"*(i+1))通信作者邮箱：#email],size:8pt,pitch:12pt)}
      }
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
    if n.len()==1 and n.first()==0 and get("intro_numbering")=="none"{none}else{n.map(str).join(".")}
  })
  show heading:set block(sticky:true,above:5.5pt,below:5.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-sans,size:12pt,weight:"regular")
  show heading.where(level:1):set block(above:8pt,below:6pt)
  show heading.where(level:3):set text(font:zh-sans,size:10.5pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption.where(kind:table):set text(font:zh-sans,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):set block(above:8pt,below:8pt)
  show figure.where(kind:image):f=>context{
    let no=if f.caption==none{none}else{numbering(f.numbering,..f.caption.counter.at(f.location()))}
    show block.where(above:.35em):b=>if b.body.func()==align{b}else{
      if no==none{b}else{full([Fig. #no #b.body],font:latin-serif,size:9pt,pitch:13pt,where:center,above:3pt)}
    }
    f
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
    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
    if p(slot("appendix")){render-appendix(slot("appendix"), bare:{heading(numbering:none)[附录]})}
    if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  
  let manual=slots.at("bib_manual", default: none)
  if p(manual) or slots.bib_entries.len()>0{
    block(width:100%,sticky:true,above:8pt,below:15.75pt,align(center,text(font:zh-sans,size:10.5pt)[参 考 文 献]))
    let tr=(:)
    if p(get("translated_refs")){for ln in get("translated_refs").split("\n"){let v=ln.split("=");if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}}}
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    for e in slots.bib_entries{
      grid(columns:(2.4em,1fr),column-gutter:.3em,align:left+top,
        if e.label!=none{e.label}else{[]},{
          [#par([#e.body#if e.lang=="zh" and p(tr.at(e.key,default:none)){[ #linebreak()#text(font:latin-serif,tr.at(e.key))] }])#if e.target!=none{label(e.target)}]
        })
    }
    if p(manual){set par(hanging-indent:20pt);render-bib(manual,size:9pt,leading:6.65pt,entry-spacing:6.65pt)}
  }

}
