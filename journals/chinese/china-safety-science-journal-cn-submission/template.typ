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
  let has-grant=named and p(get("funding"))
  let ca=au.filter(a=>a.at("corresponding",default:false))
  let contact=if p(get("corresponding")){get("corresponding")}else{ca.map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")}
  let author(a,en:false)={
    let n=if en{a.name_en}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>x==y)+1))
    let mark=if not en and p(contact) and a in ca{"**"}else{""}
    [#n#if p(mark) or (units.len()>1 and ids.len()>0){super(mark + (if units.len()>1{ids.join(",")}else{""}))}]
  }
  let full(w,font:zh-serif,size:10.5pt,pitch:15.6pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,w)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:42.5pt,top:46pt,bottom:46pt),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  set columns(gutter:19.5pt)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:11pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let front=block(width:100%,{
  full([#meta.title#if has-grant{super("*")}],font:zh-sans,size:20pt,pitch:24pt,where:center,weight:"bold",below:14pt)
  if au.len()>0{
    full([#au.map(a=>author(a)).join("，")],font:zh-kai,size:14pt,pitch:19pt,where:center)
  }
  if units.len()>0{
    full([( #units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1) ]}#u]).join([；#linebreak()]) )],font:zh-fangsong,size:10.5pt,pitch:15.6pt,where:center,below:10pt)
  }
  let classes=(("subject_code","学科分类代码："),("clc","中图分类号："),("document_code","文献标志码：")).filter(((k,s))=>p(get(k)))
  if classes.len()>0{full(classes.map(((k,s))=>[#strong(s)#get(k)]).join("　"),size:9pt,pitch:14.2pt,below:3pt)}
  if p(slot("abstract")){full([#text(font:zh-sans,weight:"bold")[【摘　要】]　#slot("abstract")],font:zh-fangsong)}
  if meta.keywords_list.len()>0{full([#text(font:zh-sans,weight:"bold")[【关键词】]　#meta.keywords_list.join("；　")],font:zh-fangsong)}
  if p(get("title_en")){full(get("title_en"),font:latin-serif,size:14pt,pitch:19pt,where:center,weight:"bold",above:14pt,below:10pt)}
  let ena=au.filter(a=>p(a.at("name_en",default:none)))
  if ena.len()>0{full(ena.map(a=>author(a,en:true)).join(", "),font:latin-serif,where:center,below:3pt)}
  if units.any(u=>p(en-unit(u))){full([( #units.enumerate().filter(((i,u))=>p(en-unit(u))).map(((i,u))=>[#if units.len()>1{[#(i+1) ]}#en-unit(u)]).join([;#linebreak()]) )],font:latin-serif,where:center,below:10pt)}
  if p(slot("abstract-en")){full([#strong[Abstract:]　#slot("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{full([#strong[Keywords:]　#meta.keywords_en_list.join("; ")],font:latin-serif,below:8pt)}
  })
  let notes=block(width:100%,{
    if has-grant{full([#text("*")　基金项目：#get("funding")],size:9pt,pitch:13.5pt)}
    if named and p(contact){full([#text("**")　通信作者：#contact],size:9pt,pitch:13.5pt)}
  })
  let body=slot("body")
  let first=body.fields().at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([引言],[绪论],[前言])
  set heading(numbering:(..args)=>{let n=args.pos();if intro{n.at(0)=n.first() - 1};numbering("1.1",..n)})
  show heading:set block(sticky:true,above:7pt,below:5.1pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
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
      let panel-and-title=block(width:100%,above:8pt,below:8pt,{align(center,panel);v(4pt);f.caption;full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center);note})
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
      let head=block(width:100%,sticky:true,above:7pt,below:5pt,{f.caption;full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center)})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))}
      else{show block:set block(breakable:true);head;t;note;v(7pt)}
    }
  }
  set table(stroke:.4pt,align:left+top,inset:(x:2pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set math.equation(numbering:"(1)",number-align:end)
  let main()={
    body
    if p(slot("appendix")){{
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
    if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  }
  context{
    set page(columns:2)
    if measure(front,width:510.3pt).height+measure(notes,width:510.3pt).height > 660pt{
      set page(columns:1)
      front
      notes
      set page(columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if has-grant or (named and p(contact)){place(bottom,scope:"parent",float:true,clearance:10pt,block(width:100%,{line(length:35%,stroke:.5pt);notes}))}
    }
    main()
  let manual=slots.at("bib_manual", default: none)
  if p(manual) or slots.bib_entries.len()>0 or (named and (p(get("first_bio")) or p(get("contact_address")) or p(get("contact_postcode")) or p(get("contact_phone")) or p(get("contact_email")))){
    if p(manual) or slots.bib_entries.len()>0{
    full([参考文献],font:zh-sans,size:9pt,pitch:14.2pt,where:center,weight:"bold",above:8pt,below:7pt,sticky:true)
    let tr=(:)
    if p(get("translated_refs")){for ln in get("translated_refs").split("\n"){let v=ln.split("=");if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}}}
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:5.2pt,spacing:5.2pt)
    for e in slots.bib_entries{
      grid(columns:(2.6em,1fr),column-gutter:.35em,align:left+top,
        if e.label!=none{e.label}else{[]},{
          [#par(e.body)#if e.target!=none{label(e.target)}]
          if e.lang=="zh" and p(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
        })
    }
    if p(manual){render-bib(manual,size:9pt,leading:5.2pt,entry-spacing:5.2pt)}
    }
  if named and p(get("first_bio")){full([#strong[作者简介：]#get("first_bio")],above:10pt)}
  let contact-details=(("contact_address","通信地址："),("contact_postcode","邮编："),("contact_phone","联系电话："),("contact_email","E-mail：")).filter(((k,s))=>p(get(k)))
  if named and contact-details.len()>0{full(contact-details.map(((k,s))=>[#strong(s)#get(k)]).join("；"),size:9pt,pitch:14.2pt,above:5pt)}
  }
  }
}
