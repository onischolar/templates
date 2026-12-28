#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering: (..args) => "附录" + numbering("1.1", ..args.pos()), supplement: [附录])
    show figure.where(kind: image): set figure(supplement: [附图], numbering: "1")
    show figure.where(kind: table): set figure(supplement: [附表], numbering: "1")
    set math.equation(numbering: n => "（A" + str(n) + "）", supplement: [式])
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    if not items.any(it => it.func() == heading and it.depth == 1) { heading[ ] }
    doc
  }
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let face=zh-serif
  let fmt(x,s:12pt,f:face,w:"regular")=text([#x],font:f,size:s,weight:w)
  let plain(x)=block(width:100%,{set par(first-line-indent:0pt);x})
  let cen(x)=align(center,plain(x))
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31mm,top:28mm,bottom:23mm),
    header:none,footer:context cen(fmt(counter(page).display(),s:9pt,f:latin-serif)),footer-descent:5mm)
  set text(font:face,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let num(..n)={
    let ns=n.pos();let i=ns.last()
    if ns.len()==1{numbering("一",i)+"、"}else if ns.len()==2{[（#numbering("一",i)）]}
    else if ns.len()==3{str(i)+"."}else{[（#i）]}
  }
  set heading(numbering:num)
  show heading:h=>context{
    let n=h.level
    let lab=if h.numbering!=none{[ #(if h.supplement==[附录]{[#numbering(h.numbering, ..counter(heading).at(h.location())) ]}else{num(..counter(heading).at(h.location()))})]}else{[]}
    let label=fmt([#lab#h.body],s:if n==1{14pt}else{12pt},w:"bold")
    block(width:100%,above:if n==1{16pt}else{4pt},below:if n==1{12pt}else{3pt},sticky:true,
      if n==1{cen(label)}else{plain(pad(left:2em,label))})
  }
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else{[（#n）]}
  let identity=not meta.is_blind and (authors.len()>0 or get("funding")!="" or slots.at("author-note",default:none)!=none or slots.at("acknowledgements",default:none)!=none)
  
  show footnote.entry:set text(font:face,size:7.5pt)
  show footnote.entry:set par(first-line-indent:(amount:2em,all:true),leading:2pt,spacing:0pt)
  let author-note={
    let post=get("postal_codes").replace("；",";").split(";")
    let corr=authors.position(a=>a.at("corresponding",default:false)==true)
    for (i,a) in authors.enumerate(){
      let unit=a.at("affiliation",default:"")
      let mail=a.at("email",default:"")
      let zip=post.at(i,default:"")
      let tail=((if i==(if corr==none{0}else{corr}){[（通讯作者）]}else{[]}),
        (if unit!=""{[，#unit]}else{[]}),
        (if zip!=""{[，邮政编码：#zip]}else{[]}),
        (if mail!=""{[，电子信箱：#mail]}else{[]})).join()
      par([#a.name#tail。])
    }
    if get("funding")!=""{par(fmt(get("funding"),s:7.5pt))}
    if "author-note" in slots{slots.at("author-note")}
    if "acknowledgements" in slots{slots.acknowledgements}
  }
  // Editorial-office guidance: identifying information is on a separate page,
  // not in the manuscript body, even for the complete named submission.
  if identity {
    page(footer:none,header:none,numbering:none, {
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:12pt)
      cen(fmt(meta.title,s:16pt))
      if get("subtitle")!="" {v(4pt);cen(fmt(get("subtitle"),s:14pt))}
      v(18pt)
      author-note
    })
    counter(page).update(1)
  }
  cen(fmt(meta.title,s:16pt));v(7pt)
  if get("subtitle")!=""{v(4pt);cen(fmt(get("subtitle"),s:14pt))}
  if "abstract" in slots or meta.keywords_list.len()>0{
    v(20pt)
    if "abstract" in slots{
      block({
        set text(font:zh-fangsong,size:10.5pt);set par(justify:true,leading:5pt)
        [#fmt([内容摘要：],s:10.5pt,w:"bold")#h(.6em)#slots.abstract]
      })
    }
    if meta.keywords_list.len()>0{
      v(4pt);block([#fmt([关键词：],s:10.5pt,w:"bold")#h(.6em)#fmt(meta.keywords_list.join("　"),s:10.5pt,f:zh-fangsong)])
    }
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set figure.caption(separator:h(.7em))
  set figure(gap:5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):f=>{
    show figure.caption:c=>cen(fmt(c,s:9pt,f:zh-sans))
    show grid:g=>align(center,g)
    block(above:10pt,below:14pt,f)
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>context{
    let kids=f.body.at("children",default:())
    let newtab=t=>{
      let first=t.children.at(0,default:none)
      if first!=none and first.func()==table.header{
        let n=first.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page(){block(width:100%,inset:(bottom:5pt),{
          cen([续表 #if f.caption!=none{f.caption.counter.display(f.numbering)}])})})
        table(columns:(1fr,)*n,align:t.at("align",default:auto),table.header(repeat,..first.children),..t.children.slice(1))
      }else{t}
    }
    let styled(t)={
      show table:set text(font:zh-fangsong,size:10.5pt)
      show table:set par(first-line-indent:0pt,leading:2pt)
      set table(inset:(x:4pt,y:4pt),stroke:.35pt)
      newtab(t)
    }
    if f.caption!=none and kids.len()>0 and kids.first().func()==table{
      block(breakable:true,above:8pt,below:12pt,{
        block(width:100%,sticky:true,below:4pt,
          grid(columns:(auto,1fr,auto),column-gutter:.5em,
            fmt([#f.caption.supplement #f.caption.counter.display(f.numbering)],s:12pt),
            cen(fmt(f.caption.body,s:12pt)),[]))
        styled(kids.first())
        if kids.len()>1{
          for note in kids.slice(1){plain(fmt(note,s:9pt))}
        }
      })
    }else{
      show table:t=>styled(t)
      show figure.caption:c=>cen(fmt(c,s:12pt))
      block(above:8pt,below:12pt,f)
    }
  }
  slots.body
  if slots.bib_entries.len()>0{
    v(12pt);plain(fmt([参考文献],s:10.5pt,w:"bold"));v(4pt)
    {set text(font:face,size:7.5pt);set par(first-line-indent:(amount:2em,all:true),leading:4pt,justify:true);slots.at("bib_manual", default: none)}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(font:if e.lang=="zh"{face}else{latin-serif},size:7.5pt)
        set par(first-line-indent:(amount:2em,all:true),leading:4pt,justify:true)
        [#par(e.body)#if e.target!=none{label(e.target)}]
      })
    }
  }else if slots.at("bibliography",default:none) not in (none,[]){v(12pt);plain(fmt([参考文献],s:10.5pt,w:"bold"));v(4pt);set text(font:face,size:7.5pt);set par(first-line-indent:(amount:2em,all:true),leading:4pt,justify:true);slots.bibliography}
  if "appendix" in slots{
    v(10pt)
    render-appendix(slots.appendix)
  }
  if "abstract-en" in slots or "summary-zh" in slots{
    pagebreak(weak:true)
    if get("title_en")!=""{cen(fmt(get("title_en"),s:16pt,f:latin-serif,w:"bold"))}
    if get("subtitle_en")!=""{v(5pt);cen(fmt(get("subtitle_en"),s:12pt,f:latin-serif))}
    if "abstract-en" in slots{
      v(14pt);cen(fmt([Summary],s:14pt,f:latin-serif,w:"bold"));v(8pt)
      {set text(font:latin-serif,lang:"en");slots.at("abstract-en")}
      if meta.keywords_en_list.len()>0{v(8pt);plain([#strong[Keywords:] #fmt(meta.keywords_en_list.join("; "),f:latin-serif)])}
    }
    if "summary-zh" in slots{
      pagebreak(weak:true);cen(fmt([英文梗概中文参照],s:14pt,w:"bold"));v(8pt);slots.at("summary-zh")
    }
  }
}
