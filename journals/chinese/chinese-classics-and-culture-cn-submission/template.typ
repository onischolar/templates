#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=meta.authors
  let allunits=authors.map(a=>a.affiliation_list).flatten()
  let names=allunits.map(u=>u.name).filter(n=>n!="").dedup()
  let unit-list(a,en:false)=a.affiliation_list.map(u=>if en {u.at("name_en",default:"")}else{u.name}).filter(x=>x!="").dedup()
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  set document(title:meta.title,author:if named{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:25.4mm,
    footer:context{
      set text(font:latin-serif,size:10.5pt)
      align(center,counter(page).display("1"))
    },
    footer-descent:30%)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7.5pt,spacing:7.5pt)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let num(..values)={
    let ns=values.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}
    else if ns.len()==2{"（"+numbering("一",n)+"）"}
    else if ns.len()==3{str(n)+"."}
    else if ns.len()==4{"（"+str(n)+"）"}
    else{circ(n)}
  }
  set heading(numbering:num)
  show heading:it=>block(width:100%,above:17.2pt,below:17.2pt,sticky:true,{
    set par(first-line-indent:0pt,leading:7.5pt,justify:false)
    let n=if it.numbering==none{[]}else{context [#counter(heading).display(it.numbering)#h(.35em)]}
    align(left,text(font:zh-serif,size:if it.level==1{14pt}else if it.level==2{12pt}else{12pt},weight:if it.level==1{"bold"}else{"regular"},[#n#it.body]))
  })
  show heading.where(level:3):hd=>context{
    [#if hd.numbering!=none{numbering(hd.numbering,..counter(heading).at(hd.location()))}#h(.5em)#hd.body。]
  }
  show heading.where(level:4):hd=>context{
    [#if hd.numbering!=none{numbering(hd.numbering,..counter(heading).at(hd.location()))}#h(.5em)#hd.body。]
  }
  let run-in(content)={
    let seq=content.fields().at("children",default:(content,))
    let i=0
    while i < seq.len(){
      let x=seq.at(i)
      if x.func()==heading and x.depth>=3{
        let j=i+1
        while j < seq.len() and seq.at(j).func() in (parbreak,[ ].func(),metadata){j += 1}
        let next=seq.at(j,default:none)
        if next==none or next.func() in (heading,figure,list,enum,list.item,enum.item,terms,terms.item,block,math.equation,v,raw,pagebreak,grid,table,align,columns){
          x
          i += 1
        }else{
          let end=j
          while end < seq.len() and not (seq.at(end).func() in (parbreak,heading,figure,list,enum,list.item,enum.item,terms,terms.item,block,math.equation,v,raw,pagebreak,grid,table,align,columns)){end += 1}
          for anchor in seq.slice(i+1,j).filter(z=>z.func()==metadata){anchor}
          par(first-line-indent:0pt,[#x#seq.slice(j,end).join()])
          i=end
        }
      }else{x;i += 1}
    }
  }
  let foot=counter(footnote)
  let star(_)= text("*")
  let mark(n,p)=context{
    let first=query(footnote).find(x=>x.location().page()==p and x.numbering!=star)
    circ(if first==none{n}else{calc.max(1,n - foot.at(first.location()).first() + 1)})
  }
  set footnote(numbering:n=>context mark(n,here().page()))
  let native=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:10pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    show link:l=>if l.dest in native{l.body}else{l}
    block(width:100%,[#h(2em)#link(loc,if e.note.numbering==star{text("*")}else{mark(foot.at(loc).first(),loc.page())})#h(.5em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==link and b.dest in native{flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(inset:(x:4pt,y:3pt),align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let people=authors.map(a=>a.name+if unit-list(a).len()>0{"，"+unit-list(a).join("、")}else{""}).join("；")
  block(width:100%,below:16pt,sticky:true,align(center,plain(text(font:zh-serif,size:20pt,weight:"regular",meta.title))))
  if ok(get("title_en")){block(width:100%,sticky:true,align(center,plain(text(font:latin-serif,size:12pt,get("title_en")))))}
  if ok(slots.at("abstract",default:none)){
    block(width:100%,above:12pt,below:6pt,plain([#strong[摘要：]#slots.abstract]))
  }
  if meta.keywords_list.len()>0{block(width:100%,below:6pt,plain([#strong[关键词：]#meta.keywords_list.join("；")]))}
  v(6pt)
  {
    show link:l=>if l.dest in native{l.body}else{l}
    notes(run-in(slots.body))
    if named and "acknowledgements" in slots{heading(numbering:none)[致谢];notes(slots.acknowledgements)}
    if "appendix" in slots{heading(numbering:none)[附录];notes(slots.appendix)}
  }
  // The publisher calls for footnotes, not an automatically generated bibliography.
  // Keep user-provided manuscript reference material rather than discarding it.
  let manual=(slots.at("bib_manual", default: none))
  if manual not in (none,[],[ ]){heading(numbering:none)[参考文献];render-bib(manual,size:10.5pt,leading:4pt,entry-spacing:4pt)}
  if ok(slots.at("abstract-en",default:none)) or meta.keywords_en_list.len()>0{
    v(6pt)
    set text(font:latin-serif,size:10.5pt,lang:"en")
    if ok(slots.at("abstract-en",default:none)){block(sticky:meta.keywords_en_list.len()>0,plain([#strong[Abstract]#h(1em)#slots.at("abstract-en")]))}
    if meta.keywords_en_list.len()>0{plain([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")])}
  }
  if named and (ok(people) or ok(get("author_bio")) or ok(get("contact"))){
    pagebreak(weak:true)
    block(width:100%,sticky:true,align(center,text(font:zh-serif,size:16pt,weight:"bold")[作者信息]))
    plain([题名：#meta.title])
    if ok(people){plain([作者及单位：#people])}
    if ok(get("author_bio")){plain([作者简介：#get("author_bio")])}
    if ok(get("contact")){plain([联系信息：#get("contact")])}
    if ok(get("funding")){plain([基金项目：#get("funding")])}
  }
}
