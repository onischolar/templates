#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{box(stroke:.35pt,radius:50%,inset:.8pt,text(size:.7em,str(n)))}
  let en-unit(n)={
    let x=records.find(u=>u.name==n and has(u.at("name_en",default:none)))
    if x!=none{x.name_en}
  }
  let author(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>units.position(x=>x==u)+1)
    [#n#if units.len()>1 and ids.len()>0{super(ids.map(circ).join())}]
  }
  let centered(c,font:zh-serif,size:10.5pt,weight:"regular",pitch:13.8pt,above:0pt,below:auto)=block(
    width:100%,sticky:true,above:above,below:if below==auto{pitch - size}else{below},{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size)
      align(center,c)
    })
  let paragraph(c,font:zh-serif,size:10.5pt,pitch:13.8pt,weight:"regular")={
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:true)
    c
    parbreak()
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,top:72pt,bottom:72pt))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.3pt,spacing:3.3pt,justify:true)
  centered(meta.title,size:16pt,weight:"bold",pitch:22pt,below:9pt)
  if authors.len()>0{centered(authors.map(a=>author(a)).join("　"),weight:"bold")}
  for (i,u) in units.enumerate(){
    centered([#if units.len()>1{[#circ(i+1)]}（#u）],weight:"regular")
  }
  if has(s("abstract")){paragraph([#strong[摘要]#h(.5em)#s("abstract")])}
  if meta.keywords_list.len()>0{paragraph([#strong[关键词]#h(.5em)#meta.keywords_list.join("；")])}
  if has(g("clc")){paragraph([#strong[中图分类号]#h(.5em)#g("clc")])}
  if has(g("title_en")){centered(g("title_en"),size:16pt,pitch:22pt,font:latin-serif,weight:"bold",above:8pt)}
  let eng=authors.filter(a=>has(a.at("name_en",default:none)))
  if eng.len()>0{centered(eng.map(a=>author(a,en:true)).join(", "),font:latin-serif,weight:"bold")}
  for (i,u) in units.enumerate().filter(((i,u))=>has(en-unit(u))){
    centered([#if units.len()>1{[#circ(i+1)]} (#en-unit(u))],font:latin-serif)
  }
  if has(s("abstract-en")){paragraph([#strong[Abstract] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{paragraph([#strong[Key words] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  let contact=if named{
    if has(g("correspondence")){g("correspondence")}
    else{authors.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if has(a.at("email",default:none)){[，#a.email]}]).join("；")}
  }else{[]}
  let notes=(
    if has(contact){[#strong[通信作者]#h(.5em)#contact]}else{[]},
    if named and has(g("funding")){[#strong[基金项目]#h(.5em)#g("funding")]}else{[]},
    if named and has(g("funding_en")){[#strong[Foundation Items]#h(.5em)#g("funding_en")]}else{[]}
  ).filter(has)
  if notes.len()>0{
    place(bottom,float:true,clearance:10pt,{
      line(length:35%,stroke:.5pt)
      for v in notes{paragraph(v,size:9pt,pitch:13pt)}
    })
  }
  set heading(numbering:(..ns)=>{
    let p=ns.pos()
    if p.len()==1{str(p.first())+"."}else{numbering("1.1",..p)}
  })
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set block(sticky:true,above:3.3pt,below:3.3pt)
  set footnote.entry(clearance:10pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3.3pt,spacing:3.3pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  let bilingual(f,tail,prefix)={
    let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
    show block:b=>if b.body.func()!=align{
      align(center,text(font:latin-serif,size:10.5pt,[#prefix #n #b.body]))
    }
    tail
  }
  let annotations(tail)={
    show block:b=>if b.body.func()==align{b}
    tail
  }
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    if f.caption==none{f}
    else if parts.len() < 2 {
      block(width:100%,sticky:true,align(center,f.body))
      block(width:100%,below:3.3pt,align(center,f.caption))
    }else{
      let tail=parts.slice(1).join()
      block(width:100%,sticky:true,above:6pt,below:5pt,align(center,parts.first()))
      f.caption
      bilingual(f,tail,[Fig.])
      annotations(tail)
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      let tail=parts.slice(1).join()
      block(width:100%,sticky:true,above:6pt,below:3.3pt,{
        f.caption
        bilingual(f,tail,[Tab.])
      })
      show block:set block(breakable:true)
      align(center,t)
      annotations(tail)
    }
  }
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.3pt,spacing:3.3pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  if has(s("appendix")){{
      let ap-content=s("appendix")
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
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")){
    heading(numbering:none)[参考文献]
    if (has(g("translated_refs")) or has(g("reference_text"))) and slots.bib_entries.len()>0{
      let tr=(:)
      for ln in g("translated_refs").split("\n"){
        let p=ln.split("=")
        if p.len()>1 and p.first()!=""{tr.insert(p.first(),p.slice(1).join("="))}
      }
      let corrections=g("reference_text").split("\n").map(ln=>ln.split("｜")).filter(p=>p.len()==2 and has(p.last()))
      let entries=slots.bib_entries.map(e=>{
        let c=corrections.find(p=>p.first()==e.key)
        if c!=none{e.insert("body",text(c.last()))}
        let trans=tr.at(e.key,default:none)
        if has(trans){e.body=[#e.body#linebreak()#text(font:latin-serif,trans)]}
        e
      })
      let manual=s("bib_manual")
      if has(manual){render-bib(manual,size:10.5pt,leading:3.3pt)}
      render-bib(oni-bib-default(entries:entries),size:10.5pt,leading:3.3pt)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:3.3pt)}
  }
  if named and has(s("biography")){
    heading(numbering:none)[作者简介]
    {
      set image(width:2.5cm,height:3.2cm,fit:"contain")
      show figure.where(kind:image): f=>align(left,f.body)
      let bio=s("biography")
      let pieces=bio.fields().at("children",default:(bio,))
      let start=0
      for (i,c) in pieces.enumerate(){
        if c.func()==parbreak{
          let end=i+1
          while end < pieces.len() and pieces.at(end).func()!=parbreak{end+=1}
          let next=pieces.slice(i+1,end)
          if next.any(x=>x.func()==figure){
            block(width:100%,sticky:true,pieces.slice(start,i).join())
          }else{
            pieces.slice(start,i).join()
            parbreak()
          }
          start=i+1
        }
      }
      pieces.slice(start).join()
    }
  }
}
