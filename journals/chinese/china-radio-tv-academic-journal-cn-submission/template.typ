
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={

  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  let authors=if meta.is_blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,"",[])
  let cn=latin-serif+zh-serif
  let mark(i)=if i<=50{numbering("①",i)}else{box(stroke:.35pt,radius:50%,inset:.7pt,text(size:.65em,str(i)))}
  let ank(i)=label("crt-note-"+str(i))
  let r(c)=c.func()==link and repr(c.dest).starts-with("<oni-ref-")
  let unnest(c)=if c.func()==footnote{unnest(c.body)}else if c.has("children"){c.children.map(unnest).join()}else{c}
  let targets(c)=if r(c){(c.dest,)}else if c.func()==footnote{targets(c.body)}else if c.has("children"){c.children.map(targets).flatten().dedup()}else if c.has("body"){targets(c.body)}else{()}
  let row(c,sz:10.3pt,pitch:18.5pt,font:cn,weight:"regular",where:center,above:0pt,below:0pt)=if ok(c){
    block(width:100%,sticky:true,above:above,below:below,{
      set text(font:font,size:sz,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - sz,spacing:pitch - sz,justify:false)
      align(where,c)
    })
  }
  let frame=(width:214mm,height:285mm,margin:(x:20mm,top:25mm,bottom:20mm),header:none,footer:none,numbering:none)
  set page(..frame,columns:2)
  set columns(gutter:4mm)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:4.9pt,spacing:4.9pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: _=>[]
  set heading(numbering:(..p)=>{let n=p.pos();if n.len()==1{numbering("一、",n.first())}else if n.len()==2{numbering("（一）",n.last())}else if n.len()==3{numbering("1.",n.last())}else{numbering("(1)",n.last())}})
  show heading:set text(font:cn,size:10.5pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
  show heading.where(level:1):set text(font:(zh-sans+latin-sans),weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:8pt,below:4.9pt)
  show heading:set align(left)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:cn,size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set block(above:15.4pt,below:15.4pt)
  show figure.where(kind:table):f=>context{
    let carry=block(width:100%,above:15.4pt,below:15.4pt,breakable:true,{
      if f.caption!=none{block(width:100%,sticky:true,above:0pt,below:f.gap,align(center,f.caption))}
      {show block:set block(breakable:true);align(center,f.body)}
    })
    if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:5pt,carry);place.flush()}else{carry}
  }
  set table(stroke:.45pt,align:left+top,inset:(x:2pt,y:2pt))
  show table.cell:set text(font:cn,size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let front=block(width:100%,{
    row(meta.title,sz:26pt,pitch:34pt,weight:"bold",below:8pt)
    if ok(g("subtitle")){row([——#g("subtitle")],sz:16pt,pitch:23pt,below:8pt)}
    if authors.len()>0{row([◎ #authors.map(a=>a.name).join("　")],sz:10.5pt,pitch:15.4pt,font:zh-sans+latin-sans,below:18pt)}
    if ok(s("abstract")) or meta.keywords_list.len()>0{
      pad(x:17pt,{
        set text(font:zh-kai+latin-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
        set par(first-line-indent:(amount:21pt,all:true),leading:4.9pt,spacing:4.9pt,justify:true)
        if ok(s("abstract")){[#text(font:zh-sans,weight:"bold")[摘　要：]#s("abstract")]}
        if meta.keywords_list.len()>0{par([#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
      })
    }
  })
  context{
    if measure(front,width:174mm).height>550pt {
      set page(..frame,columns:1)
      front
    }else{place(top,scope:"parent",float:true,clearance:15.4pt,front)}
  }
  set footnote(numbering:mark)
  show figure.where(scope:"parent"):f=>{
  show footnote:n=>[#metadata(n.location()) <crt-float-note>#n]
  f
 }
 let end-c=counter("crt-end")
  {
    show footnote:n=>{
      end-c.step()
      context{
        let i=end-c.get().first()
        [#metadata((i,n.body,n.location())) <crt-note>#if query(<crt-float-note>).any(x=>x.value==n.location()){super(mark(i))}else{super(link(ank(i),mark(i)))}]
      }
    }
    s("body")
    if ok(s("appendix")){{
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
  }
  context{
    let floats=query(<crt-float-note>).map(x=>x.value)
    let ns=query(<crt-note>).filter(x=>x.value.at(2) not in floats)
    let manual-notes=slots.at("bib_manual", default: none)
    if ns.len()>0 or ok(manual-notes){
      v(15.4pt)
      block(width:100%,sticky:true,above:4pt,below:5pt,align(left,text(font:zh-sans,size:9pt,weight:"bold")[注释：]))
      set text(font:cn,size:9.5pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:16pt,leading:5.9pt,spacing:5.9pt,justify:true)
      let seen=()
      for n in ns{
        let (i,b,_)=n.value
        let first=targets(b).filter(t=>t not in seen)
        seen+=first
        par([#metadata(none)#ank(i)#for t in first{[#metadata(none)#t]}#link(n.location(),mark(i))#h(.35em)#unnest(b)])
      }
      if ok(manual-notes){manual-notes}
    }
  }
  if authors.len()>0{
    let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(ok).dedup()
    let info=(
      if units.len()>0 {[作者单位：#units.join("；")]}else{none},
      if ok(g("author_role")){g("author_role")}else{none},
      if ok(g("funding")){[基金项目：#g("funding")]}else{none}
    ).filter(ok)
    if info.len()>0{row([（#info.join("；")）],sz:10.5pt,pitch:15.4pt,where:left,font:zh-kai+latin-serif,above:8pt)}
    if ok(s("acknowledgements")){row([致谢：#s("acknowledgements")],sz:10.5pt,pitch:15.4pt,where:left,font:zh-kai+latin-serif)}
    if ok(g("postal_address")){row([通信地址：#g("postal_address")],sz:9.5pt,pitch:14pt,where:left)}
    if ok(g("postcode")){row([邮政编码：#g("postcode")],sz:9.5pt,pitch:14pt,where:left)}
    if ok(g("phone")){row([联系电话：#g("phone")],sz:9.5pt,pitch:14pt,where:left)}
    let emails=authors.map(a=>a.at("email",default:"")).filter(ok).dedup()
    if ok(g("contact_email")) and g("contact_email") not in emails{emails.push(g("contact_email"))}
    if emails.len()>0{row([电子邮箱：#emails.join("；")],sz:9.5pt,pitch:14pt,where:left)}
  }
}
