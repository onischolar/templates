#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%96%87%E8%89%BA%E4%BA%89%E9%B8%A3/%E6%96%87%E8%89%BA%E4%BA%89%E9%B8%A3.csl")
  let emit-auto = other-style and slots.bib_entries.len()>0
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
  let mark(i)=[（#i）]
  let ank(i)=label("wyzm-note-"+str(i))
  let is-target(c)=c.func()==link and repr(c.dest).starts-with("<oni-ref-")
  let targets(c)=if is-target(c){(c.dest,)}else if c.func()==footnote{targets(c.body)}else if c.has("children"){c.children.map(targets).flatten().dedup()}else if c.has("body"){targets(c.body)}else{()}
  let unnest(c)=if c.func()==footnote{unnest(c.body)}else if c.has("children"){c.children.map(unnest).join()}else{c}
  let end-c=counter("wyzm-endnotes")
  let note-show(n)={
    end-c.step()
    context{
      let i=end-c.get().first()
      [#metadata((i,n.body)) <wyzm-note>#super(link(ank(i),mark(i)))]
    }
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom,footer-descent:19pt)
  set text(font:face,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  row(meta.title,size:22pt,font:face,weight:"bold",above:14pt,below:12pt)
  if has(g("subtitle")){row([——#g("subtitle")],size:15pt,above:4pt,below:8pt)}
  if aa.len()>0{row(aa.map(a=>a.name).join(h(1em)),size:12pt,above:6pt,below:12pt)}
  {
    show footnote:n=>note-show(n)
    if has(s("abstract")){row([#text(weight:"bold")[内容提要：]#s("abstract")],size:10.5pt,pos:left)}
    if meta.keywords_list.len()>0{row([#text(weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:10.5pt,pos:left)}
    let hnum(..n)={let a=n.pos();let i=a.last()
      if a.len()==1{[#numbering("一",i)、]}else if a.len()==2{[（#numbering("一",i)）]}else if a.len()==3{[#i. ]}else{[（#i）]}
    }
    set heading(numbering:hnum)
    show heading:h=>block(width:100%,sticky:true,above:11pt,below:8pt,{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(if h.level==1{center}else{left},text(h,font:face,size:12pt,weight:"bold"))
    })
    show quote.where(block:true):q=>block(width:100%,above:7pt,below:7pt,{
      set text(font:(..zh-fangsong,..latin-serif),size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
      pad(x:2em,q.body)
      if q.attribution!=none{align(right,q.attribution)}
    })
    set figure(gap:6pt,placement:none)
    show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
      text(c,size:10.5pt)
    }))
    set table(stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.5pt}),align:left+top,inset:(x:3pt,y:2pt))
    show table:set text(size:10.5pt)
    show table:set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
    show table:t=>align(center,block(breakable:true,stroke:(bottom:.8pt),t))
    show figure.where(kind:table):f=>context{
      let bits=f.body.fields().at("children",default:(f.body,))
      let t=bits.first()
      if f.caption==none or t.func()!=table{f}
      else{
        let tail=bits.slice(1).join()
        let tr={show block:x=>if x.body.func()!=align{x.body};tail}
        let note={show block:x=>if x.body.func()==align{align(left,x.body.body)};tail}
        let compact=t.children.len()<=9
        block(width:100%,above:12pt,below:12pt,breakable:not compact,{
          block(width:100%,sticky:true,below:6pt,{f.caption;align(center,tr)})
          {show block:set block(breakable:true);t}
          note
        })
      }
    }
    set math.equation(numbering:"(1)",supplement:[式])
    if has(s("body")){s("body")}
    if has(s("appendix")){render-appendix(s("appendix"))}
    if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],pos:left,size:10.5pt)}
  }
  if named and has(g("funding")){row([\[#g("funding")\]],size:10.5pt,pos:left,above:12pt)}
  context{
    let ns=query(<wyzm-note>)
    let manual=(slots.at("bib_manual", default: none))
    if ns.len()>0 or (not emit-auto and has(manual)){
      block(width:100%,sticky:true,above:15pt,below:8pt,text(font:sans,weight:"bold")[注释：])
      set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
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
          let first=all-targets.filter(t=>t not in seen)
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
      if not emit-auto and has(manual){manual}
    }
  }
  if emit-auto{parbreak();slots.at("bibliography",default:none)}
  if aa.len()>0{
    let units=aa.map(a=>{
      let names=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if names.len()>0{if aa.len()>1{[#a.name：#names.join("、")]}else{names.join("、")}}else{none}
    }).filter(has)
    if units.len()>0{row([（作者单位：#units.join("；")）],size:10.5pt,pos:right,above:12pt)}
    let mail=if has(g("contact_email")){g("contact_email")}else{aa.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")}
    if has(g("author_role")){row([职称：#g("author_role")],size:10.5pt,pos:left)}
    if has(g("postal_address")){row([通讯地址：#g("postal_address")],size:10.5pt,pos:left)}
    if has(g("postcode")){row([邮政编码：#g("postcode")],size:10.5pt,pos:left)}
    if has(g("contact_phone")){row([电话：#g("contact_phone")],size:10.5pt,pos:left)}
    if has(mail){row([邮箱：#mail],size:10.5pt,pos:left)}
  }
  if has(g("title_en")){row(g("title_en"),size:14pt,font:latin-serif,above:12pt,sticky:has(s("abstract-en")) or meta.keywords_en_list.len()>0)}
  if has(s("abstract-en")){show footnote:n=>note-show(n);row([Abstract: #s("abstract-en")],size:10.5pt,font:latin-serif,pos:left)}
  if meta.keywords_en_list.len()>0{row([Keywords: #meta.keywords_en_list.join("; ")],size:10.5pt,font:latin-serif,pos:left)}
}
