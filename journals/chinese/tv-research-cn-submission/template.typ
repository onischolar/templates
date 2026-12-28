#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show footnote.entry:_=>[]
  set footnote.entry(separator:none)
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=10.5pt
  let pitch=16.2pt
  let lead=pitch - size
  let width=174mm
  let gutter=6mm
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:calc.max(.25*fs,pitch - fs),spacing:lead,first-line-indent:0pt,justify:where==left)
      align(where,if indent>0pt{[#h(indent,weak:false)#c]}else{c})
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(paper:"a4",margin:(x:18mm,y:24mm),header:none,footer-descent:10mm,numbering:"1")
  set page(..frame,columns:2)
  set columns(gutter:gutter)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  set footnote(numbering:circ)
  show figure.where(scope:"parent"):f=>{
  show footnote:n=>[#metadata(n.location()) <tvr-float-note>#n]
  f
 }
 show footnote:n=>context{
    let i=query(selector(<tvr-note>).before(here(),inclusive:false)).len()+1
    [#metadata((i,flatten(n.body),n.location()))<tvr-note>#if query(<tvr-float-note>).any(x=>x.value==n.location()){super(circ(i))}else{super(link(label("tvr-note-"+str(i)),circ(i)))}]
  }
  let summary=block(width:100%,{
    if has("abstract"){row([#strong[摘　要：]#s("abstract")],fs:9pt,font:zh-sans,gap:3pt,indent:2em)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("　")],fs:9pt,font:zh-sans,gap:3pt,indent:2em)}
    if g("title_en")!=""{row(g("title_en"),fs:12pt,font:latin-serif,weight:"bold",gap:5pt)}
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],fs:9pt,font:latin-serif,gap:3pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif,gap:3pt)}
  })
  let front=block(width:100%,{
    row(meta.title,fs:29pt,font:zh-sans,where:left,gap:10pt)
    if g("subtitle")!=""{row([——#g("subtitle")],fs:17pt,font:zh-sans,gap:7pt)}
    if authors.len()>0{row(authors.map(a=>a.name).join("　"),fs:12pt,font:zh-sans,gap:6pt)}
    if has("abstract") or meta.keywords_list.len()>0 or g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
      block(width:87%,stroke:(left:.5pt,right:.5pt),inset:(x:12pt,y:5pt),above:lead,below:lead,{
        place(top+left,dx:-12pt,dy:-5pt,line(length:7pt,stroke:.5pt))
        place(bottom+left,dx:-12pt,dy:5pt,line(length:7pt,stroke:.5pt))
        place(top+right,dx:12pt,dy:-5pt,line(length:7pt,stroke:.5pt))
        place(bottom+right,dx:12pt,dy:5pt,line(length:7pt,stroke:.5pt))
        summary
      })
    }
  })
  context{
    if measure(front,width:width).height>500pt{
      set page(..frame,columns:1)
      front
    }else{place(top,scope:"parent",float:true,clearance:15pt,front)}
  }
  let nfmt(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[#n. ]}
    else if a.len()==3{[（#n）]}
    else{[#circ(n)]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else if h.numbering==nfmt {nfmt(..counter(heading).at(h.location()))} else {[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      pad(left:2em,text(font:if h.level==1{zh-sans}else{zh-kai},weight:"bold",[#n#h.body]))
    })
  }
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set text(size:9pt,font:face)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure.where(kind:table):f=>context{
    show footnote:n=>if f.scope=="parent" and f.placement!=none{[#metadata(n.location()) <tvr-float-note>#n]}else{n}
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:(_,y)=>(bottom:if y==0{.45pt}else{none}))
    show table:set text(size:8.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=if f.scope=="parent" or page.columns==1{width}else{(width - gutter)/2}
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("tvr-table-start-"+str(no))
      show table.cell:c=>context{
        let head=c.y==0
        let here-pos=here().position()
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let second-column=page.columns>1 and f.scope!="parent" and first.x < 105mm and here-pos.x > 105mm
        let continued=head and (here-pos.page>first.page or second-column)
        let label=block(width:tw,above:0pt,below:3pt,align(left,text(size:9pt)[续表 #no]))
        let extra=if continued{measure(label,width:tw).height+7pt}else{0pt}
        block(width:if same{tw*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(label))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:tw,stroke:.5pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      let content=block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:w).height>10*pitch,{
        [#metadata(none)#start]
        f.caption
        v(8pt,weak:false)
        f.body
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:5pt,content)}else{content}
    }
  }

  s("body")
  if has("appendix"){
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = numbering("A", calc.max(1, counter(heading).get().at(0, default: 1))) + str(n)
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  context{
    let floats=query(<tvr-float-note>).map(x=>x.value)
    let notes=query(<tvr-note>).filter(x=>x.value.at(2) not in floats)
    if notes.len()>0{
      block(sticky:true,row([引文注释],fs:9pt,font:zh-sans,weight:"bold"))
      for n in notes{
        let (number,body,_)=n.value
        let i=number - 1
        block(width:100%,above:3pt,below:3pt,breakable:true,{
          set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
          set par(first-line-indent:0pt,hanging-indent:1.8em,leading:4pt,spacing:4pt,justify:true)
          [#link(n.location(),circ(i+1))#h(.5em)#body#label("tvr-note-"+str(i+1))]
        })
      }
    }
  }
  if has("bibliography") or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:9pt,font:zh-sans,weight:"bold"))
    render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt,hanging-indent:18pt)
  }
  if authors.len()>0{
    let units=authors.filter(a=>a.affiliation_list.len()>0).map(a=>{
      let u=a.affiliation_list.map(v=>v.name).dedup()
      [#a.name#if u.len()>0{[：#u.join("；")]}]
    }).join("；")
    if units not in (none,[], ""){row([#strong[作者单位：]#units],fs:9pt)}
    if g("author_bio")!=""{row([#strong[作者简介：]#g("author_bio")],fs:9pt)}
    if g("funding")!=""{row([#strong[基金项目：]#g("funding")],fs:9pt)}
    let mails=authors.filter(a=>a.at("email",default:"") not in (none,"")).map(a=>[#a.name：#a.email]).join("；")
    if g("contact")!="" or mails not in (none,[], ""){row([#strong[联系方式：]#g("contact")#if mails not in (none,[], ""){[ #mails]}],fs:9pt)}
    if has("acknowledgements"){row([致谢：#s("acknowledgements")],fs:9pt)}
  }
}
