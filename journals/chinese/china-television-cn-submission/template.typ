#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%96%B0%E9%97%BB%E4%B8%8E%E4%BC%A0%E6%92%AD%E7%A0%94%E7%A9%B6/%E6%96%B0%E9%97%BB%E4%B8%8E%E4%BC%A0%E6%92%AD%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let face=(..zh-serif,..latin-serif).dedup()
  let row(c,size:14pt,font:face,weight:"regular",pos:center,above:5.5pt,below:5.5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:pos==left)
    align(pos,c)
  })
  let mark(i)=if i<=50 {numbering("①",i)}else{box(stroke:.4pt,radius:50%,inset:.8pt,text(size:.65em,str(i)))}
  let ank(i)=label("ctv-note-"+str(i))
  let is-target(c)=c.func()==link and repr(c.dest).starts-with("<oni-ref-")
  let targets(c)=if is-target(c){(c.dest,)}else if c.func()==footnote{targets(c.body)}else if c.has("children"){c.children.map(targets).flatten().dedup()}else if c.has("body"){targets(c.body)}else{()}
  let unnest(c)=if c.func()==footnote{unnest(c.body)}else if c.has("children"){c.children.map(unnest).join()}else{c}
  let end-c=counter("ctv-endnotes")
  let note-show(n)={
    end-c.step()
    context{
      let i=end-c.get().first()
      [#metadata((i,n.body)) <ctv-note>#super(link(ank(i),mark(i)))]
    }
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom,footer-descent:19pt)
  set text(font:face,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  row(meta.title,size:14pt,font:face,weight:"regular",above:10pt,below:12pt)
  if has(g("subtitle")){row([——#g("subtitle")],size:14pt,above:4pt,below:8pt)}
  if aa.len()>0{row(aa.map(a=>a.name).join(h(1em)),size:14pt,above:6pt,below:12pt)}
  {
    show footnote:n=>note-show(n)
    if has(s("abstract")){row([#text(weight:"bold")[内容摘要：]#s("abstract")],size:14pt,pos:left)}
    if meta.keywords_list.len()>0{row([#text(weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:14pt,pos:left)}
    if aa.len()>0 {
      let info=aa.map(a=>{
        let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
        if units.len()>0 {[#a.name：#units.join("、")]}else{none}
      }).filter(has)
      if info.len()>0 {row([作者信息：#info.join("；")],pos:left)}
      if has(g("author_role")) {row(g("author_role"),pos:left)}
      if has(g("funding")) {row([基金项目：#g("funding")],pos:left)}
    }
    let hnum(..n)={let a=n.pos();let i=a.last()
      if a.len()==1{[#numbering("一",i)、]}else if a.len()==2{[（#numbering("一",i)）]}else if a.len()==3{[#i. ]}else{[（#i）]}
    }
    set heading(numbering:hnum)
    show heading:h=>context {
      let special=h.level==1 and h.body in ([引言],[结语])
      let first=query(heading.where(level:1)).first(default:none)
      if special and first!=none and h.location()==first.location() {counter(heading).update(0)}
      block(width:100%,sticky:true,above:10pt,below:7pt,{
        set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
        align(left,text(if special {h.body}else{h},font:face,size:14pt,weight:"bold"))
      })
    }
    set figure(gap:6pt,placement:none)
    show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(1em))
    show figure:set block(above:10pt,below:10pt)
    show figure.caption:set text(font:face,size:14pt)
    show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    show figure.caption:set align(center)
    show figure.caption.where(position:top):set block(sticky:true)
    set table(align:left+top,inset:(x:3pt,y:2pt))
    show table:set text(size:14pt)
    show table:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    set math.equation(numbering:"(1)",supplement:[式])
    if has(s("body")){s("body")}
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
    if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],pos:left,size:14pt)}
  }
  context{
    let ns=query(<ctv-note>)
    let manual=if other-style {none} else {slots.at("bib_manual", default: none)}
    if ns.len()>0 or has(manual){
      block(width:100%,sticky:true,above:15pt,below:8pt,text(font:face,weight:"bold")[注释：])
      set text(size:14pt,top-edge:14pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:true)
      let groups=g("note_groups").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last())).map(x=>{
        let tokens=x.first().split(regex("[,，、;；\\s]+")).filter(has)
        let ids=if tokens.all(y=>y.match(regex("^\\d+$"))!=none){tokens.map(int).dedup().sorted()}else{()}
        (ids:ids,body:x.last())
      }).filter(z=>z.ids.len()>0 and z.ids.all(i=>ns.any(n=>n.value.first()==i)))
      let used=()
      let seen=()
      for n in ns{
        let (i,b)=n.value
        if i not in used{
          let grp=groups.find(x=>i==x.ids.first() and not x.ids.any(y=>y in used))
          let members=if grp==none{(n,)}else{grp.ids.map(i=>ns.find(m=>m.value.first()==i))}
          used+=members.map(m=>m.value.first())
          let all-targets=members.map(m=>targets(m.value.last())).flatten().dedup()
          let first=if other-style {()} else {all-targets.filter(t=>t not in seen)}
          seen+=first
          par([
            #for m in members{[#metadata(none)#ank(m.value.first())]}
            #for t in first{[#metadata(none)#t]}
            #for m in members{link(m.location(),mark(m.value.first()))}
            #h(.3em)
            #if grp==none{unnest(b)}else{text(grp.body)}
          ])
        }
      }
      if has(manual){manual}
    }
  }
  if other-style and (slots.bib_entries.len()>0 or slots.at("bib_manual",default:none) not in (none,[],[ ])) {
    parbreak()
    slots.at("bibliography", default: none)
  }
  if aa.len()>0{
    pagebreak(weak:true)
    let units=aa.map(a=>{
      let names=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if names.len()>0{if aa.len()>1{[#a.name：#names.join("、")]}else{names.join("、")}}else{none}
    }).filter(has)
    block(width:100%,sticky:true,above:16pt,below:7pt,text(weight:"bold")[作者信息])
    row([姓名：#aa.map(a=>a.name).join("、")],pos:left)
    if units.len()>0 {row([工作单位：#units.join("；")],pos:left)}
    let mail=if has(g("contact_email")){g("contact_email")}else{aa.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")}
    if has(g("author_role")){row([职称：#g("author_role")],size:14pt,pos:left)}
    if has(g("postal_address")){row([通讯地址：#g("postal_address")],size:14pt,pos:left)}
    if has(g("postcode")){row([邮政编码：#g("postcode")],size:14pt,pos:left)}
    if has(g("contact_phone")){row([联系电话：#g("contact_phone")],size:14pt,pos:left)}
    if has(g("wechat")){row([微信号：#g("wechat")],pos:left)}
    if has(mail){row([邮箱：#mail],size:14pt,pos:left)}
  }
  if has(g("ai_statement")) {row([AI使用声明：#g("ai_statement")],pos:left,above:12pt)}
}
