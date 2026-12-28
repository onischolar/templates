#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(v)=v not in (none,[], "")
  let cn=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let kai=zh-kai
  let tri=g("layout")!="single"
  let w=660.47pt
  let page-h=867.4pt
  let fullw=w - 136pt
  let gut=12pt
  let col=(fullw - 2*gut)/3
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{[ & ]}else{[，]})
  let addresses={let a=units.map(u=>[#if units.len()>1{[#num(u). ]}#u]);if a.len()>0{[(#a.join([；]))]}}
  let row(c,fs:9.5pt,pitch:13.5pt,font:cn,weight:"regular",style:"normal",at:left,above:0pt,below:0pt,indent:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let notes=if blind{()}else{
    let fields=(("funding","基金项目："),("first_author_bio","作者简介："),("corresponding_author_bio","通信作者："))
    fields.filter(v=>ok(g(v.first()))).map(v=>[#v.last()#g(v.first())])
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:w,height:page-h,margin:(inside:85pt,outside:51pt,top:56pt,bottom:64pt),columns:if tri{3}else{1},header:none,numbering:"1",number-align:right)
  set columns(gutter:gut)
  set text(font:cn,size:9.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:19pt,all:true),leading:4pt,spacing:4pt,justify:true)
  set footnote.entry(separator:line(length:35mm,stroke:.45pt),clearance:8pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:hei,size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let front(with-note:true)=block(width:100%,breakable:true,{
    let bits=meta.title.split("——")
    let main=bits.first()
    row([#main#if with-note and notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],fs:26.8pt,pitch:35.3pt,font:hei,below:5pt)
    if bits.len()>1{row("——"+bits.slice(1).join("——"),fs:17.5pt,pitch:25pt,font:kai,below:4pt)}
    if ok(g("title_en")){row(g("title_en"),fs:14.2pt,pitch:19.5pt,font:latin-serif,weight:"bold",style:"italic",below:4pt)}
    if authors.len()>0{
      let cnames=names()
      let enames=names(en:true)
      row([■#cnames#if ok(enames){[#h(.7em)#enames]}],fs:9.5pt,pitch:13.5pt,font:cn,below:2pt)
      row(addresses,fs:9pt,pitch:13.5pt,font:kai,below:5pt)
    }
    if ok(sl("abstract")){row([#text(font:hei,weight:"bold")[摘 要：]#sl("abstract")],fs:9.7pt,pitch:14pt,font:kai)}
    if meta.keywords_list.len()>0{row([#text(font:hei,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:9.5pt,pitch:14pt,font:kai)}
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:8.5pt,pitch:14pt,font:latin-serif+zh-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:8.5pt,pitch:14pt,font:latin-serif+zh-serif)}
    v(19pt)
  })
  let note-panel=block(width:100%,breakable:true,{
    set text(font:hei,size:8.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    notes.join(linebreak())
  })
  context{
    if tri{
      let front-height=measure(front(with-note:false),width:fullw).height
      let note-height=if notes.len()>0{measure(note-panel,width:fullw).height}else{0pt}
      if front-height+note-height > 600pt or note-height>120pt {
        set page(columns:1)
        front()
      }else{
        place(top,scope:"parent",float:true,clearance:1pt,front(with-note:false))
        if notes.len()>0{place(bottom,scope:"parent",float:true,clearance:5pt,note-panel)}
      }
    }else{front()}
  }
  if notes.len()>0{counter(footnote).update(0)}
  set heading(numbering:"1.1")
  show heading:set text(font:hei,size:9.5pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:4pt)
  show heading.where(level:2):set text(font:hei,size:9.3pt,weight:"regular")
  show heading.where(level:3):set text(font:cn,size:9.3pt,weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:3pt)
  show figure.where(kind:table):set figure(gap:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.4em))
  show figure.caption:set text(font:kai,size:8.55pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:10pt,below:10pt)
  set table(stroke:none,align:left+top,inset:(x:2pt,y:2pt),fill:(x,y)=>if y==0{luma(77%)}else{luma(90%)})
  show table.cell:set text(font:kai,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    let head=if t.func()==table{t.children.at(0,default:none)}else{none}
    if head==none or head.func()!=table.header or f.caption==none{f}else{
      let token=("furniture-table",f.location())
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let caption-row=table.cell(colspan:t.columns.len(),fill:none,stroke:none,inset:0pt,align:left,context{
        let anchor=query(metadata).find(x=>x.value==token)
        let carry=anchor!=none and (here().page()>anchor.location().page() or (tri and f.scope!="parent" and here().position().x > anchor.location().position().x+col*.6))
        if carry{block(width:100%,above:0pt,below:0pt,{text(font:kai,size:8.55pt)[表#no（续）];v(4pt)})}
      })
      let rendered={
        block(width:100%,sticky:true,above:10pt,below:f.gap,{metadata(token);f.caption})
        align(left,{
          show block:set block(breakable:true)
          table(columns:t.columns,inset:t.at("inset",default:(x:2pt,y:2pt)),align:t.at("align",default:left+top),stroke:none,
            fill:(x,y)=>if y==0{none}else if y==1{luma(77%)}else{luma(90%)},
            table.header(caption-row,table.hline(stroke:.6pt),..head.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.6pt))
        })
        bits.slice(1).join()
        v(10pt)
      }
      if tri and f.scope=="parent" and f.placement!=none{
        if measure(block(width:fullw,rendered)).height > page-h - 140pt{set page(columns:1);rendered}else{
          place(top,scope:"parent",float:true,clearance:4pt,block(width:100%,breakable:false,rendered))
        }
      }else{rendered}
    }
  }
  sl("body")
  if ok(sl("appendix")){
    let appendix-content = sl("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],at:left,above:5pt)}
  if slots.bib_entries.len()>0 or sl("bibliography") not in (none,[],[ ]){
    block(width:100%,sticky:true,above:8pt,below:4pt,row([#strong[参考文献：]],font:hei,fs:9.5pt,pitch:13.5pt))
    let manual=slots.at("bib_manual", default: none)
    if manual not in (none,[],[ ]){render-bib(manual,size:9pt,leading:4.1pt,entry-spacing:4.1pt,hanging-indent:16pt)}
    if slots.bib_entries.len()>0{
      set text(font:kai,size:9.3pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4.2pt,spacing:4.2pt)
      for e in slots.bib_entries{
        [#block(width:100%,breakable:false,grid(columns:(18pt,1fr),align:left+top,e.label,e.body))#if e.target!=none{label(e.target)}]
      }
    }
  }
}
