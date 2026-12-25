#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let unit-list(a)=a.affiliation_list.map(u=>u.name).filter(ok).dedup()
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:186mm,height:266mm,margin:(inside:87.9pt,outside:65.2pt,top:88pt,bottom:72pt),
    header:context{
      let p=here().page()
      set text(font:zh-serif,size:8pt)
      if calc.odd(p){align(left,text(font:zh-strong)[佛学研究])}
      else{align(right,block(width:100%,{
        align(right,text(font:zh-kai,meta.title))
        align(right,line(length:35%,stroke:.3pt))
      }))}
    },header-ascent:36pt,
    footer:context{
      set text(font:zh-serif,size:8pt)
      align(if calc.odd(here().page()){left}else{right},[·#counter(page).display()·])
    },footer-descent:20pt)
  set text(font:zh-serif,size:10.3pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21.8pt,all:true),justify:true,leading:7.8pt,spacing:7.8pt)
  let body=sl("body")
  let hs=body.at("children",default:(body,)).filter(x=>x.func()==heading and x.depth==1)
  let no-first=hs.len()>0 and hs.first().body in ([引言],[前言],[绪论],[Introduction])
  let last-title(h)=h.body in ([结论],[结语],[余论],[Conclusion])
  set heading(numbering:(..vs)=>{
    let ns=vs.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}
    else if ns.len()==2{"（"+numbering("一",n)+"）"}
    else if ns.len()==3{str(n)+"."}
    else{"（"+str(n)+"）"}
  })
  show heading:h=>context{
    let first=not (no-first and h.depth==1 and h.body==hs.first().body)
    let n=if h.numbering==none or not first or last-title(h){[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:22pt,below:10pt,sticky:true,{
      set par(first-line-indent:0pt,leading:7.8pt,justify:false)
      align(if h.depth==1{center}else{left},text(font:zh-strong,size:if h.depth==1{11.8pt}else{10.3pt},weight:"bold",[#if n!=[]{n;[ ]}#h.body]))
    })
  }
  let foot=counter(footnote)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let star(_)=text("*")
  let mark(n,p)=context{
    let first=query(footnote).find(x=>x.location().page()==p and x.numbering!=star)
    circ(if first==none{n}else{calc.max(1,n - foot.at(first.location()).first() + 1)})
  }
  set footnote(numbering:n=>context mark(n,here().page()))
  let native=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    show link:l=>if l.dest in native{l.body}else{l}
    block(width:100%,[#h(2em)#link(loc,if e.note.numbering==star{text("*")}else{mark(foot.at(loc).first(),loc.page())})#h(.7em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==link and b.dest in native{b.body}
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
  show raw:set text(font:mono-stack)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set math.equation(numbering:"(1)",supplement:[式])
  set table(stroke:.35pt,inset:(x:3pt,y:3pt),align:left+top)
  show table.cell:set text(font:zh-serif,size:9.4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-strong,size:9.8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(center)
  set figure.caption(separator:h(.5em))
  v(23pt)
  block(width:100%,sticky:true,below:12pt,align(center,plain(text(font:zh-strong,size:15.8pt,[#meta.title#if named and ok(get("funding")){footnote(numbering:star,get("funding"))}]))))
  if authors.len()>0{
    block(width:100%,sticky:true,below:20pt,align(center,plain(text(font:zh-kai,size:10.3pt,authors.map(a=>a.name).join("　")))))
  }
  let people=authors.map(a=>a.name+if unit-list(a).len()>0{"，"+unit-list(a).join("、")}else{""}).join("；")
  if ok(sl("abstract")) or meta.keywords_list.len()>0 or ok(people) or (named and (ok(get("author_bio")) or ok(get("contact")))){
    block(width:100%,above:6pt,below:18pt,{
      set text(font:zh-fangsong,size:10.3pt)
      set par(first-line-indent:(amount:21.8pt,all:true),leading:7.7pt,spacing:7.7pt,justify:true)
      if ok(sl("abstract")){[#text(font:zh-strong)[内容提要：]#sl("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-strong)[关键词：]#meta.keywords_list.join("　")];parbreak()}
      if named and (ok(people) or ok(get("author_bio"))){[#text(font:zh-strong)[作者简介：]#people#if ok(get("author_bio")){if ok(people){[；]};get("author_bio")}];parbreak()}
      if named and ok(get("contact")){[#text(font:zh-strong)[联系方式：]#get("contact")]}
    })
  }
  {
    show link:l=>if l.dest in native{l.body}else{l}
    let content-body=body
    let unnumbered-parent=false
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading{
        if item.depth==1{unnumbered-parent=item.body in ([引言],[前言],[绪论],[Introduction],[结论],[结语],[余论],[Conclusion])}
        if item.depth==1 and unnumbered-parent{{set heading(numbering:none);notes(item)}}else{notes(item)}
      }else{notes(item)}
    }
    if named and ok(sl("acknowledgements")){heading(numbering:none)[致谢];notes(sl("acknowledgements"))}
    if ok(sl("appendix")){heading(numbering:none)[附录];notes(sl("appendix"))}
  }
  let manual=slots.at("bib_manual",default:none)
  if ok(manual){heading(numbering:none)[参考文献];render-bib(manual,size:8pt,leading:5pt)}
}
