#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let authors=if meta.is_blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let fmt(x,s:11.5pt,f:zh-serif,w:"regular")=text(x,font:f,size:s,weight:w)
  let plain(x)=block(width:100%,{set par(first-line-indent:0pt);x})
  let cen(x)=align(center,plain(x))
  let names=authors.map(a=>a.name).join("　")
  let width=134mm
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:181mm,height:256mm,margin:(x:23.5mm,top:32mm,bottom:32mm),
    numbering:none,header:none,footer-descent:9mm,
    footer:context align(right,fmt([·#counter(page).display()·],s:10pt)))
  set text(font:zh-serif,size:11.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6.6pt,spacing:6.6pt)
  let nfmt(..n)={
    let vs=n.pos();let i=vs.last()
    if vs.len()==1{[#numbering("一",i)　]}else if vs.len()==2{[（#numbering("一",i)）]}
    else if vs.len()==3{[#i. ]}else{[（#i）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let l=h.level
    let label=if h.numbering==none{[]}else if h.numbering==nfmt {nfmt(..counter(heading).at(h.location()))} else {[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,sticky:true,above:if l==1{16pt}else{7pt},below:if l==1{13pt}else{7pt},
      if l==1{cen(fmt([#label#h.body],s:14pt,f:zh-sans,w:"regular"))}
      else{plain(pad(left:2em,fmt([#label#h.body],f:zh-serif)))})
  }
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else{str(n)}
  set footnote.entry(gap:3pt,indent:1em)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let note={
    let postal=get("postal_codes").replace("；",";").split(";")
    let parts=authors.enumerate().map(((i,a))=>{
      let unit=a.affiliation_list.map(u=>u.name).dedup().join("；")
      let zip=postal.at(i,default:"")
      let mail=a.at("email",default:"")
      [#a.name#if a.at("corresponding",default:false){[（通讯作者）]}#if unit not in (none,""){[：#unit]}#if zip!=""{[　#zip]}#if mail!=""{[　电子信箱：#mail]}]
    })
    if parts.len()>0{parts.join("；")+[。]}
    if get("funding")!=""{par(get("funding"))}
    if "acknowledgements" in slots{par(slots.acknowledgements)}
  }
  line(length:100%,stroke:1.2pt)
  v(-3pt)
  line(length:100%,stroke:.35pt)
  v(18pt)
  cen(fmt(meta.title,s:20.5pt,f:zh-sans,w:"regular"))
  if authors.len()>0{
    v(14pt)
    cen([#fmt(names,s:14.5pt,f:zh-kai)#footnote(numbering:_=>"*",note)])
  }
  if "abstract" in slots or meta.keywords_list.len()>0{
    v(16pt)
    line(length:100%,stroke:.5pt)
    v(3pt)
    block(width:100%,inset:(x:4mm),{
      set text(font:zh-kai,size:11.5pt)
      set par(first-line-indent:(amount:2em,all:true),leading:6.6pt,spacing:6.6pt)
      if "abstract" in slots{[#fmt([内容提要],f:zh-sans,w:"regular")　#slots.abstract]}
      if meta.keywords_list.len()>0{par([#fmt([关 键 词],f:zh-sans,w:"regular")　#meta.keywords_list.join("　")])}
    })
    line(length:100%,stroke:.5pt)
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):f=>{
    show figure.caption:c=>cen(fmt(c,s:10.5pt,f:zh-sans,w:"regular"))
    f
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(bottom:if y==0{.5pt}else{none}))
    show table:set text(size:9.8pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show figure.caption:c=>block(width:100%,sticky:true,above:0pt,below:0pt,
      grid(columns:(auto,1fr,auto),column-gutter:6pt,
        fmt([#c.supplement#c.counter.display(c.numbering)],s:10.5pt,f:zh-sans,w:"regular"),
        cen(fmt(c.body,s:10.5pt,f:zh-sans,w:"regular")),[]))
    let kids=f.body.at("children",default:())
    let t=if kids.len()>0 and kids.first().func()==table{kids.first()}else{none}
    if t!=none and f.caption!=none{
      let same=t.columns.all(x=>x==auto)
      let w=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let label=block(width:w,above:0pt,below:0pt,align(left,fmt([续表 #no],s:10.5pt,f:zh-sans,w:"regular")))
        let extra=if continued{measure(label,width:w).height+6pt}else{0pt}
        block(width:if same{w*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(label))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:w,stroke:.5pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      block(above:12pt,below:12pt,breakable:true,f)
    }else{block(above:12pt,below:12pt,breakable:true,f)}
  }
  slots.body
  context{
    let bib=slots.at("bibliography",default:[])
    if slots.at("bib_entries",default:()).len()>0 or measure(bib,width:width).height>0pt{
      v(6pt)
      plain(fmt([参考文献：],s:10pt,f:zh-sans,w:"regular"))
      render-bib(bib,size:10pt,leading:6.4pt,entry-spacing:6.4pt,hanging-indent:0pt)
    }
  }
  if "appendix" in slots{
    v(10pt)
    let app-label = [附录]
    let app = slots.appendix
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #ns.first()] } else { numbering("1.1", ..ns) }
    }
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind: image): set figure(numbering: "1", supplement: [附图])
    show figure.where(kind: table): set figure(numbering: "1", supplement: [附表])
    show math.equation.where(block: true): set math.equation(numbering: "(1)", supplement: [附录式])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label 1])
      counter(heading).update(1)
    }
    app
  }
  if "abstract-en" in slots or get("title_en")!=""{
    v(20pt)
    if get("title_en")!=""{cen(fmt(get("title_en"),s:12pt,f:latin-serif,w:"bold"));v(6pt)}
    if authors.len()>0 and get("author_names_en")!=""{cen(fmt(get("author_names_en"),s:10.5pt,f:latin-serif));v(6pt)}
    set text(font:latin-serif,size:10.5pt,lang:"en")
    set par(first-line-indent:(amount:2em,all:true),leading:6.7pt,spacing:6.7pt)
    if "abstract-en" in slots{[*Abstract:* #slots.at("abstract-en")]}
    if meta.keywords_en_list.len()>0{par([*Key words:* #meta.keywords_en_list.join(", ")])}
    if get("jel_codes")!=""{par([*JEL codes:* #get("jel_codes")])}
  }
}
