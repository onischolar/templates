#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(v)=v!=none and v!="" and v!=[]
  let circle(n)=if n>=1 and n<=20{str.from-unicode(9311+n)}else{numbering("(1)",n)}
  let note-id(n)=label("flc-note-"+str(n))
  let frame=(paper:"a4",margin:(x:72pt,top:58pt,bottom:50pt),header:context{
    set text(font:zh-serif,size:8pt)
    align(if calc.rem(counter(page).get().first(),2)==0{left}else{right},[中国外语])
  },numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:14pt)
  set text(font:zh-serif,size:9.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.6pt,spacing:5.6pt,justify:true)
  let plain(c)={
    set par(first-line-indent:0pt,justify:false)
    c
  }
  let field(k,c)=block(width:100%,above:0pt,below:0pt,{
    set text(font:zh-fangsong,size:10.4pt)
    set par(first-line-indent:0pt,justify:true,leading:4.7pt,spacing:4.7pt)
    [#text(font:zh-sans,weight:"bold",k)#c]
  })
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:10pt,below:5.6pt)
  show heading.where(level:1):set text(font:zh-sans,size:13pt,weight:"bold")
  set footnote(numbering:circle)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  // The journal prints explanatory notes, including the funding note, as endnotes before references.
  show footnote: f=>context{
    let n=counter(footnote).at(f.location()).first()
    if query(<flc-float-note>).any(x=>x.value==f.location()){super(circle(n))}else{super(link(note-id(n),circle(n)))}
  }
  let grant=named and p(get("funding"))
  let front=block(width:100%,{
    block(width:100%,sticky:true,below:15pt,plain(text(font:zh-serif,size:22.7pt,[#meta.title#if grant{super(link(note-id(1),circle(1)))}])))
    if p(slot("abstract")){field([摘　要：],slot("abstract"))}
    if meta.keywords_list.len()>0{field([主题词：],meta.keywords_list.join("；"))}
    if p(get("clc")) or p(get("document_code")){
      field([],[
        #if p(get("clc")){[#strong[中图分类号：]#get("clc")]}
        #if p(get("document_code")){[　　#strong[文献标识码：]#get("document_code")]}
      ])
    }
  })
  context{
    if measure(front,width:451.2pt).height > 590pt{
      set page(..frame,columns:1)
      front
    }else{place(top,scope:"parent",float:true,clearance:12pt,front)}
  }
  set figure.caption(separator:h(.7em))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,c))
  show figure.where(kind:image):set block(above:9pt,below:9pt)
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or parts.len() < 2{f}
    else{
      let panel=parts.first()
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let notes={show block:b=>if b.body.func()==align{b};tail}
      let b={
        align(center,panel);v(4pt);f.caption;align(left,text(font:latin-serif,size:9pt,eng));notes
      }
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,b)}else{b}
    }
  }
  show figure.where(kind:table):f=>context{
    show footnote:fn=>context{
      let n=counter(footnote).at(fn.location()).first()
      if f.scope=="parent" and f.placement!=none{
        [#metadata(fn.location()) <flc-float-note> #super(circle(n))]
      }else{super(link(note-id(n),circle(n)))}
    }

    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Table #no #b.body]};tail}
      let notes={show block:b=>if b.body.func()==align{b};tail}
      let head=block(width:100%,sticky:true,above:6pt,below:5pt,{f.caption;align(left,text(size:9pt,eng))})
      if f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;notes}))
      }else{
        show block:set block(breakable:true)
        head;t;notes;v(6pt)
      }
    }
  }
  set table(stroke:none,align:left+top,inset:(x:2.5pt,y:2.5pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  if grant{counter(footnote).update(1)}
  slot("body")
  if p(slot("appendix")){render-appendix(slot("appendix"))}
  if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  context{
    let floats=query(<flc-float-note>).map(x=>x.value)
    let notes=query(footnote).filter(x=>x.location() not in floats)
    if grant or notes.len()>0 or p(slot("notes")){
      block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:9.5pt,weight:"bold",[注释]))
      if grant{grid(columns:(14pt,1fr),column-gutter:3pt,align:left+top,[#circle(1)#note-id(1)],{set text(size:9pt);set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt);get("funding")})}
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        grid(columns:(14pt,1fr),column-gutter:3pt,align:left+top,
          [#circle(n)#note-id(n)],
          {set text(size:9pt);set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt);f.body}
        )
      }
      if p(slot("notes")){set text(size:9pt);slot("notes")}
    }
  }
  let manual=(slots.at("bib_manual", default: none))
  if manual not in (none,[],[ ],"") or slots.bib_entries.len()>0{
    block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:9.5pt,weight:"bold",[参考文献]))
    if slots.bib_entries.len()>0{
      // The author-date in-text style has no numeric callouts. Number the real
      // bibliography entries in the journal's foreign-before-Chinese surname order.
      let sorted=slots.bib_entries.sorted(key:e=>e.order)
      let numeric=slots.bib_entries.any(e=>e.label!=none)
      let entries=if numeric{slots.bib_entries}else{sorted.filter(e=>e.lang!="zh")+sorted.filter(e=>e.lang=="zh")}
      set text(size:9pt)
      set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
      for (i,e) in entries.enumerate(){
        grid(columns:(1.8em,1fr),column-gutter:.4em,align:left+top,
          if numeric{e.label}else{text("["+str(i+1)+"]")},
          [#par(e.body)#if e.target!=none{label(e.target)}]
        )
      }
    }
    if manual not in (none,[],[ ],""){render-bib(manual,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:1.8em)}
  }
  if p(get("title_en")) or p(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    {
      set text(font:latin-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
      if p(get("title_en")){block(sticky:true,above:8pt,below:5pt,align(center,par(justify: false, first-line-indent: 0pt, text(font:latin-sans,size:9.5pt,weight:"bold",get("title_en")))))}
      if p(slot("abstract-en")){[#strong[Abstract:] #slot("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join("; ")]}
    }
  }
  if named and (au.len()>0 or p(get("author_bio"))){
    block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:9.5pt,weight:"bold",[作者信息]))
    {
      set text(font:zh-kai,size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      for a in au{
        let us=a.affiliation_list.map(u=>u.name).filter(p).dedup()
        [#a.name#if us.len()>0{[，#us.join("；")]}#if p(a.at("email",default:none)){[，E-mail: #a.email]}]
        parbreak()
      }
      if p(get("author_bio")){get("author_bio")}
    }
  }
}
