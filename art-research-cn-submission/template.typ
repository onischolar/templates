#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  let size=8.8pt
  let pitch=15pt
  let lead=pitch - size
  let width=210mm - 105pt
  let gutter=16pt
  let cols=if g("text_columns")=="three"{3}else{2}
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,stick:false,justify:auto)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,sticky:stick,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:if justify==auto{where==left}else{justify})
      align(where,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let head=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},text(font:latin-sans,size:12pt,counter(page).display()))
  let frame=(width:210mm,height:285mm,margin:(inside:60pt,outside:45pt,top:72pt,bottom:45pt),binding:left,header:head,header-ascent:24pt,numbering:none,footer:none)
  set page(..frame,columns:cols)
  set columns(gutter:gutter)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if l.dest in native{l.body}else{l}
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  set footnote(numbering:"[1]")
  show figure.where(scope:"parent"):f=>{
  show footnote:n=>[#metadata(n.location()) <art-float-note>#n]
  f
 }
 show footnote:n=>context{
    let i=query(selector(<art-note>).before(here(),inclusive:false)).len()+1
    [#metadata((i,flatten(n.body),n.location()))<art-note>#if query(<art-float-note>).any(x=>x.value==n.location()){"["+str(i)+"]"}else{link(label("art-note-"+str(i)),[#("["+str(i)+"]")])}]
  }
  let front=block(width:100%,{
    row(meta.title,fs:25pt,font:zh-serif,weight:"bold",gap:8pt,stick:true,justify:false)
    if g("subtitle") not in (none,""){row([——#g("subtitle")],fs:16pt,font:zh-serif,weight:"bold",gap:8pt,stick:true,justify:false)}
    if authors.len()>0{row(authors.map(a=>a.name).join("　"),fs:11pt,font:zh-sans,weight:"medium",gap:10pt)}
    if has("abstract"){row([#text(font:zh-sans,weight:"medium")[内容提要：]#s("abstract")],fs:9pt,gap:8pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"medium")[关键词：]#meta.keywords_list.join("；")],fs:9pt,gap:8pt)}
  })
  context{
    if measure(front,width:width).height>500pt{
      set page(..frame,columns:1)
      front
    }else{
      place(top,scope:"parent",float:true,clearance:25pt,front)
    }
  }
  let hnum(..n)={
    let a=n.pos()
    if a.len()==1{[#numbering("一",a.last())、]}else if a.len()==2{[（#numbering("一",a.last())）]}else{[#a.last(). ]}
  }
  set heading(numbering:if g("heading_style")=="chinese"{hnum}else{none})
  show heading:h=>context block(width:100%,above:pitch,below:lead,sticky:true,{
    set text(font:zh-sans,size:if h.level==1{10pt}else{9pt},weight:"medium")
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    pad(left:2em,[#if h.numbering!=none{hnum(..counter(heading).at(h.location()))}#h.body])
  })
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(left,{
    set text(font:zh-sans,size:8pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    show footnote:n=>if f.scope=="parent" and f.placement!=none{[#metadata(n.location()) <art-float-note>#n]}else{n}
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.25pt}))
    show table:set text(size:8.8pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=if f.scope=="parent" or page.columns==1{width}else{(width - gutter*(cols - 1))/cols}
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("art-table-start-"+str(no))
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      // Row zero is the repeated continuation caption, not the column heading.
      let header-row = 1
      args.insert("stroke", (_, y) => (top: if y == header-row {.5pt}, bottom: if y == header-row {.25pt}))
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
        if next{block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(left,text(font:zh-sans,size:8.8pt)[续表 #no])))}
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
  context{
    let floats=query(<art-float-note>).map(x=>x.value)
    let notes=query(<art-note>).filter(x=>x.value.at(2) not in floats)
    let manual=slots.at("bib_manual", default: none)
    if notes.len()>0 or manual not in (none,[],[ ]){
      v(pitch)
      for n in notes{
        let (number,body,_)=n.value
        let i=number - 1
        block(width:100%,above:6.2pt,below:6.2pt,breakable:true,{
          set text(font:zh-kai+latin-serif,size:8.8pt,top-edge:8.8pt,bottom-edge:0pt)
          set par(first-line-indent:0pt,leading:6.2pt,spacing:6.2pt,justify:true)
          [#link(n.location(),"["+str(i+1)+"]")#body#label("art-note-"+str(i+1))]
        })
      }
      if manual not in (none,[],[ ]){render-bib(manual,size:8.8pt,leading:6.2pt,entry-spacing:6.2pt,hanging-indent:0pt)}
    }
  }
  if not blind{
    if has("acknowledgements"){v(pitch);row([（谢志：#s("acknowledgements")）],font:zh-kai+latin-serif)}
    if g("funding") not in (none,""){row([基金项目：#g("funding")],font:zh-kai+latin-serif)}
    if authors.len()>0{
      v(pitch)
      for a in authors{
        row([#a.name#if a.at("name_en",default:"") not in (none,""){[（#a.name_en）]}],font:zh-sans,weight:"medium",where:right,gap:lead)
        if a.affiliation_list.len()>0{row(a.affiliation_list.map(u=>u.name).dedup().join("、"),font:zh-sans,where:right,gap:lead)}
      }
    }
    if g("author_bio") not in (none,""){row(g("author_bio"),font:zh-sans,where:right,gap:lead)}
    if g("contact") not in (none,""){row(g("contact"),font:zh-sans,where:right,gap:lead)}
  }
  if g("title_en") not in (none,"") or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(pitch)
    if g("title_en") not in (none,""){row(g("title_en"),fs:13pt,font:latin-serif,weight:"bold",gap:lead,stick:has("abstract-en") or meta.keywords_en_list.len()>0,justify:false)}
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,gap:lead)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,gap:lead)}
  }
}
