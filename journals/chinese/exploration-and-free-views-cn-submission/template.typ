#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%8E%A2%E7%B4%A2%E4%B8%8E%E4%BA%89%E9%B8%A3/%E6%8E%A2%E7%B4%A2%E4%B8%8E%E4%BA%89%E9%B8%A3.csl")
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let row(c,size:10.5pt,font:face,weight:"regular",pos:center,above:5.5pt,below:5.5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  let mark(i)=numbering("①",i)
  let ank(i)=label("tsyzm-note-"+str(i))
  let is-target(c)=c.func()==link and repr(c.dest).starts-with("<oni-ref-")
  let targets(c)=if is-target(c){(c.dest,)}else if c.func()==footnote{targets(c.body)}else if c.has("children"){c.children.map(targets).flatten().dedup()}else if c.has("body"){targets(c.body)}else{()}
  let unnest(c)=if c.func()==footnote{unnest(c.body)}else if c.has("children"){c.children.map(unnest).join()}else{c}
  let end-c=counter("tsyzm-endnotes")
  let note-show(n)={
    end-c.step()
    context{
      let i=end-c.get().first()
      [#metadata((i,n.body)) <tsyzm-note>#super(link(ank(i),mark(i)))]
    }
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(inside:124pt,outside:65pt,top:115pt,bottom:68pt),
    numbering:"1",number-align:center+bottom,footer-descent:18pt)
  set text(font:face,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.6pt,spacing:6.6pt,justify:true)
  show figure:set block(above:12pt,below:12pt)
  show footnote.entry:_=>[]
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  let info(label,content)=if has(content){
    block(width:100%,above:2pt,below:2pt,{
      set text(font:sans,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
      grid(columns:(64pt,1fr),column-gutter:3pt,align:left+top,
        text(weight:"bold",label),content)
    })
  }
  row(meta.title,size:18pt,font:face,weight:"bold",above:10pt,below:10pt)
  if has(g("subtitle")){row([——#g("subtitle")],size:13pt,pos:right,above:2pt,below:12pt)}
  if aa.len()>0{
    row(aa.enumerate().map(((i,a))=>[#a.name#if aa.len()>1{super(str(i+1))}]).join(h(1.5em)),
      size:11pt,pos:right,above:5pt,below:18pt)
  }
  {
    show footnote:n=>note-show(n)
    info([【内容摘要】],s("abstract"))
    if meta.keywords_list.len()>0{info([【关 键 词】],meta.keywords_list.join("　"))}
    if aa.len()>0{
      let author-lines=aa.enumerate().map(((i,a))=>{
        let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
        [#if aa.len()>1{[#(i+1) ]}#a.name#if units.len()>0{[，#units.join("、")]}]
      })
      info([【作　　者】],[#author-lines.join("；")#if has(g("author_bio")){[。#g("author_bio")]}])
    }
    if named and has(g("funding")){info([【基金项目】],g("funding"))}
    v(21pt)
    set heading(numbering:none)
    show heading:h=>block(width:100%,sticky:true,above:15pt,below:12pt,{
      set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
      align(if h.level==1{center}else{left},text(h,font:sans,size:10.5pt,weight:"bold"))
    })
    show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    set figure(gap:5pt,placement:none)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(size:9pt)
    set table(align:left+top,inset:(x:3pt,y:2pt))
    show table:set text(size:9pt)
    show table:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    set math.equation(numbering:"(1)",supplement:[式])
    if has(s("body")){s("body")}
    if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
    if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],pos:left,size:9pt)}
    if has(g("title_en")){row(g("title_en"),size:13pt,font:latin-serif,above:14pt,sticky:has(s("abstract-en")))}
    if aa.len()>0{
      let en=aa.map(a=>a.at("name_en",default:"")).filter(has)
      if en.len()>0{row(en.join(", "),size:10pt,font:latin-serif)}
    }
    if has(s("abstract-en")){row([Abstract: #s("abstract-en")],size:9pt,font:latin-serif,pos:left)}
    if meta.keywords_en_list.len()>0{row([Keywords: #meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif,pos:left)}
  }
  context{
    let ns=query(<tsyzm-note>)
    let manual=if other-style {none} else {slots.at("bib_manual", default: none)}
    if ns.len()>0 or has(manual){
      block(width:100%,sticky:true,above:12pt,below:6pt,text(font:sans,size:9pt,weight:"bold")[注释：])
      set text(font:zh-kai,size:8pt,top-edge:8pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
      let groups=g("note_groups").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last())).map(x=>{
        let tokens=x.first().split(regex("[,，、;；\\s]+")).filter(has)
        let ids=if tokens.all(y=>y.match(regex("^\\d+$"))!=none){tokens.map(int).dedup().sorted()}else{()}
        (ids:ids,body:x.last())
      }).filter(z=>z.ids.len()>0 and z.ids.all(i=>ns.any(n=>n.value.first()==i)))
      let used=()
      let seen=()
      columns(2,gutter:14pt,{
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
      })
    }
  }
  if other-style and (slots.bib_entries.len()>0 or slots.at("bib_manual",default:none) not in (none,[],[ ])) {
    parbreak()
    slots.at("bibliography", default: none)
  }
  if aa.len()>0{
    let mail=if has(g("contact_email")){g("contact_email")}else{aa.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")}
    if has(g("postal_address")){row([通讯地址：#g("postal_address")],size:9pt,pos:left)}
    if has(g("postcode")){row([邮政编码：#g("postcode")],size:9pt,pos:left)}
    if has(g("contact_phone")){row([电话：#g("contact_phone")],size:9pt,pos:left)}
    if has(mail){row([邮箱：#mail],size:9pt,pos:left)}
  }
}
