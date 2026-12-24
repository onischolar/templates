#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=10pt
  let pitch=15.75pt
  let lead=pitch - size
  let width=411pt
  let gutter=22.7pt
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,stick:false)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,sticky:stick,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let header=context {
    set text(font:face,size:9pt)
    let running=if calc.rem(counter(page).get().first(),2)==1{
      [#if authors.len()>0{[#authors.first().name#if authors.len()>1{[等]}：]}#meta.title]
    }else{[考古　投稿稿]}
    block(width:100%,height:16pt,align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},if measure(running,width:width).height<=14pt{running}else{[考古　投稿稿]}))
    line(length:100%,stroke:.4pt)
  }
  let footer=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},text(size:7.8pt)[· #counter(page).display() ·])
  let frame=(width:186mm,height:260mm,margin:(inside:65.2pt,outside:51.1pt,top:70.8pt,bottom:57pt),binding:left,header:header,header-ascent:18pt,footer:footer,footer-descent:12pt,numbering:none)
  set page(..frame,columns:2)
  set columns(gutter:gutter)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(gap:4pt,clearance:10pt,separator:line(length:60pt,stroke:.4pt))
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let front=block(width:100%,{
    v(54pt)
    row(meta.title,fs:24pt,font:zh-serif,weight:"bold",where:center,gap:7pt,stick:true)
    if authors.len()>0{row(authors.map(a=>a.name).join("　"),fs:16pt,font:zh-fangsong+latin-serif,where:center,gap:16pt)}
    if has("abstract"){row([#text(font:zh-sans)[摘要：]#s("abstract")],fs:9pt,gap:5pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("　")],fs:9pt,gap:5pt)}
    if meta.keywords_en_list.len()>0{row([#strong[KEYWORDS: ]#meta.keywords_en_list.join("　")],fs:9pt,font:latin-serif,gap:5pt)}
    if has("abstract-en"){row([#strong[ABSTRACT: ]#s("abstract-en")],fs:9pt,font:latin-serif,gap:5pt)}
  })
  context{
    if measure(front,width:width).height>480pt{
      set page(..frame,columns:1)
      front
    }else{
      place(top,scope:"parent",float:true,clearance:20pt,front)
    }
  }
  let hnum(..n)={
    let a=n.pos()
    if a.len()==1{[#numbering("一",a.last())、]}else if a.len()==2{[（#numbering("一",a.last())）]}else if a.len()==3{[#a.last(). ]}else{[（#a.last()）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context block(width:100%,above:lead,below:lead,sticky:true,{
    let fs=if h.level==1{14pt}else{10pt}
    set text(font:if h.level==1{zh-fangsong+latin-serif}else{face},size:fs,weight:if h.level==1{"regular"}else{"bold"},top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    align(if h.level==1{center}else{left},[#if h.numbering!=none{hnum(..counter(heading).at(h.location()))}#h.body])
  })
  set figure(numbering:"一",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:face,size:9pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:.4pt)
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=if f.scope=="parent" or page.columns==1{width}else{(width - gutter)/2}
      let same=t.columns.all(x=>x==auto)
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("kg-table-start-"+str(no))
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      args.insert("stroke",.4pt)
      let raw-align=args.at("align",default:(auto,)*t.columns.len())
      args.insert("align",(i,j)=>{
        if head.func()==table.header and j==1{center+top}
        else{
          let a=if raw-align in (auto,left,right,center,left+top,right+top,center+top){raw-align}else{raw-align.at(i,default:auto)}
          if a==auto{left+top}else if a in (left,right,center){a+top}else{a}
        }
      })
      if same{args.insert("columns",(1fr,)*t.columns.len())}
      let title=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,fill:none,context{
        let pos=here().position()
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let next=pos.page>first.page or (page.columns>1 and f.scope!="parent" and pos.x>first.x+50pt)
        if next{block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(right,text(font:face,size:9pt)[续表#no])))}
      })
      let newt=if head.func()==table.header{
        table(..args,table.header(repeat:true,title,..head.children),..cells.slice(1),table.hline(stroke:.5pt))
      }else{table(..args,..cells)}
      let content=block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:w).height>10*pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        newt
        bits.slice(1).join()
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:pitch,content)}else{content}
    }
  }
  s("body")
  if has("appendix"){heading(numbering:none)[附录];set heading(numbering:none);s("appendix")}
  if not blind{
    if has("acknowledgements"){row([附记：#s("acknowledgements")])}
    if g("writer") not in (none,""){row([执笔者　#g("writer")],where:center)}
    if g("funding") not in (none,""){row([基金项目：#g("funding")])}
  }
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,align(center,text(font:zh-sans,size:12pt)[注　释]))
    let generated=slots.at("bib_entries",default:())
    let manual=(slots.at("bib_manual", default: none))
    if manual not in (none,[],[ ]){render-bib(manual,size:9pt,leading:5pt,entry-spacing:5pt)}
    if generated.len()>0{render-bib(oni-bib-default(mode:"grid",entries:generated),size:9pt,leading:5pt,entry-spacing:5pt)}
  }
  if not blind{
    for a in authors{
      let units=a.affiliation_list.map(u=>u.name).filter(x=>x not in (none,"")).dedup()
      if units.len()>0 or a.at("email",default:"") not in (none,""){
        row([#a.name#if units.len()>0{[　#units.join("、")]}#if a.at("email",default:"") not in (none,""){[　#a.email]}],fs:9pt)
      }
    }
    if g("author_bio") not in (none,""){row(g("author_bio"),fs:9pt)}
    if g("contact") not in (none,""){row(g("contact"),fs:9pt)}
  }
}
