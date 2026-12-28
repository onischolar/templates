#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let get(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=meta.authors
  let allunits=authors.map(a=>a.affiliation_list).flatten()
  let names=allunits.map(u=>u.name).filter(n=>n!="").dedup()
  let unit-list(a,en:false)=a.affiliation_list.map(u=>if en {u.at("name_en",default:"")}else{u.name}).filter(x=>x!="").dedup()
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  set document(title:meta.title,author:if named{authors.map(a=>a.name)}else{()})
  set page(width:191mm,height:266mm,margin:(x:72.7pt,top:118pt,bottom:90pt),
    header:context{
      set text(font:zh-serif,size:8.25pt)
      set par(first-line-indent:0pt,leading:2pt)
      align(center,[政治经济学评论#linebreak()#text(font:latin-serif)[China Review of Political Economy]])
      line(length:100%,stroke:.5pt)
    },
    header-ascent:28%,
    footer:context{
      set text(font:latin-serif,size:8.15pt)
      align(if calc.odd(here().page()){right}else{left},counter(page).display("1"))
    },
    footer-descent:28%)

  set text(font:zh-serif,size:9.7pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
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
    align(if it.level==1{center}else{left},text(font:if it.level==2{zh-kai}else{zh-serif},size:if it.level==1{13.1pt}else if it.level==2{11.2pt}else{9.7pt},weight:if it.level==1{"bold"}else{"regular"},[#n#it.body]))
  })
  let foot=counter(footnote)
  let star(_)= text("*")
  let native=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:8.15pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    show link:l=>if l.dest in native{l.body}else{l}
    block(width:100%,[#h(2em)#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.5em)#e.note.body])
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
  set table(stroke:none,inset:(x:4pt,y:3pt),align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let people=authors.map(a=>a.name+if unit-list(a).len()>0{"，"+unit-list(a).join("、")}else{""}).join("；")
  block(width:100%,inset:(top:48pt),below:20pt,sticky:true,align(center,plain(text(font:zh-serif,size:22.5pt,weight:"bold",meta.title))))
  if named and authors.len()>0{block(width:100%,below:25pt,sticky:true,align(center,plain(text(font:zh-kai,size:13.1pt,authors.map(a=>a.name).join("　")))))}
  if "abstract" in slots or meta.keywords_list.len()>0 or (named and (ok(people) or ok(get("author_bio")))){
    block(width:100%,above:18pt,below:14pt,{
      line(length:100%,stroke:1.6pt)
      block(width:100%,inset:(x:10.5pt,y:3pt),{
        set text(font:zh-kai,size:9.7pt)
        set par(first-line-indent:0pt,leading:7.2pt,spacing:5pt,justify:true)
        if "abstract" in slots{[#text(font:zh-strong)[内容提要]#h(.8em)#slots.abstract];parbreak()}
        if meta.keywords_list.len()>0{[#text(font:zh-strong)[关键词]#h(.8em)#meta.keywords_list.join("　")];parbreak()}
        if named{
          if ok(people) or ok(get("author_bio")){[#text(font:zh-strong)[作　者]#h(.8em)#people#if ok(get("author_bio")){[#if ok(people){[；]}#get("author_bio")]}];parbreak()}
          if ok(get("funding")){[#text(font:zh-strong)[基金项目]#h(.8em)#get("funding")];parbreak()}
          if ok(get("contact")){[#text(font:zh-strong)[联系信息]#h(.8em)#get("contact")];parbreak()}
        }
      })
      line(length:100%,stroke:1.6pt)
    })
  }
  v(6pt)
  {
    show link:l=>if l.dest in native{l.body}else{l}
    notes(slots.body)
    if named and "acknowledgements" in slots{heading(numbering:none)[致谢];notes(slots.acknowledgements)}
    if "appendix" in slots{{
      let ap-content=slots.appendix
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
        notes(run.join())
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
  // The publisher calls for footnotes, not an automatically generated bibliography.
  // Keep user-provided manuscript reference material rather than discarding it.
  let manual=(slots.at("bib_manual", default: none))
  if manual not in (none,[],[ ]){heading(numbering:none)[参考文献];render-bib(manual,size:10.5pt,leading:4pt,entry-spacing:4pt)}
  if get("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(6pt)
    set text(font:latin-serif,size:9.7pt,lang:"en")
    block(width:100%,sticky:true,{
      if get("title_en")!=""{align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
      if named{
        let ens=authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="")
        if ens.len()>0{align(center,plain(text(size:12pt,ens.join(", "),style:"italic")))}
        let eu=authors.map(a=>unit-list(a,en:true)).flatten().dedup()
        if eu.len()>0{align(center,plain(text(size:9.7pt,eu.join("; "))))}
      }
    })
    if "abstract-en" in slots{block(sticky:meta.keywords_en_list.len()>0,plain([#strong[Abstract]#h(1em)#slots.at("abstract-en")]))}
    if meta.keywords_en_list.len()>0{plain([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")])}
  }
}
