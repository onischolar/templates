#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=10.5pt
  let pitch=15.7pt
  let lead=pitch - size
  let width=162mm
  let gutter=6mm
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=block(width:100%,above:gap,below:gap,{
    set text(size:fs,font:font,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:indent,leading:calc.max(lead,pitch - fs),spacing:lead,justify:where==left)
    align(where,c)
  })
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"")!="").map(a=>if en{a.name_en}else{a.name}).join(if en{[, ]}else{[，]})
  let postal=g("postal_codes").replace("；",";").split(";")
  let units=authors.enumerate().map(((i,a))=>{
    let u=a.affiliation_list.map(v=>v.name).dedup().join("；")
    let mail=a.at("email",default:"")
    let zip=postal.at(i,default:"")
    [#a.name#if u not in (none,""){[，#u]}#if zip!=""{[（#zip）]}#if mail!=""{[，#mail]}]
  }).join("；")
  set document(title:meta.title,author:authors.map(a=>a.name))
  let footer=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},
    text(font:face,size:10.5pt)[·#counter(page).display()·])
  let frame=(width:216mm,height:291mm,margin:(x:27mm,top:30mm,bottom:28mm),
    numbering:none,header:none,footer:footer,footer-descent:10mm)
  set page(..frame,columns:2)
  set columns(gutter:gutter)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote.entry(clearance:8pt,separator:line(length:30mm,stroke:.45pt),indent:0pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let front=block(width:100%,{
    row(meta.title,fs:22pt,font:zh-sans,weight:"regular",where:center,gap:15pt)
    if authors.len()>0{row(names(),fs:14pt,font:zh-kai,where:center,gap:10pt)}
    pad(x:14.8mm,{
      if has("abstract"){row([#text(font:zh-sans)[摘要：]#s("abstract")],font:zh-kai,indent:2em,gap:0pt)}
      if meta.keywords_list.len()>0{row([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,indent:2em,gap:0pt)}
      if g("classification")!="" or g("document_code")!=""{
        row([#if g("classification")!=""{[中图分类号：#g("classification")]} #if g("document_code")!=""{[文献标识码：#g("document_code")]}],fs:9pt,indent:2em,gap:0pt)
      }
    })
  })
  let notes=if not blind and (g("funding")!="" or g("author_bio")!="" or authors.len()>0){
    block(width:100%,{
      line(length:36mm,stroke:.4pt)
      if g("funding")!=""{row([#text(font:zh-sans)[基金项目：]#g("funding")],fs:8pt,gap:3pt,indent:2em)}
      if g("author_bio")!=""{row([#text(font:zh-sans)[作者简介：]#g("author_bio")],fs:8pt,gap:3pt,indent:2em)}
      if authors.len()>0{row([#text(font:zh-sans)[作者单位：]#units],fs:8pt,gap:3pt,indent:2em)}
    })
  }else{[]}
  context{
    if measure(front,width:width).height+measure(notes,width:width).height>570pt{
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:15pt,front)
      if notes!=[]{place(bottom,scope:"parent",float:true,clearance:9pt,notes)}
    }
  }
  let nfmt(..ns)={
    let v=ns.pos();let i=v.last()
    if v.len()==1{[#numbering("一",i)、]}
    else if v.len()==2{[(#numbering("一",i))]}
    else if v.len()==3{[#i. ]}
    else{[(#i)]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      pad(left:2em,text(font:if h.level==1{zh-sans}else if h.level==2{zh-kai}else{face},size:size,weight:if h.level==1{"bold"}else{"regular"},[#n#h.body]))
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
      let start=label("oni-table-start-"+str(no))
      show table.cell:c=>context{
        let head=c.y==0
        let here-pos=here().position()
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let second-column=page.columns>1 and f.scope!="parent" and first.x < 108mm and here-pos.x > 108mm
        let continued=head and (here-pos.page>first.page or second-column)
        let label=block(width:tw,above:0pt,below:0pt,align(center,text(size:9pt)[表#no（续）]))
        let extra=if continued{measure(label,width:tw).height+5pt}else{0pt}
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
  if has("appendix"){{
      let ap-content=s("appendix")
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
        run.join()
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
  if not blind and has("acknowledgements"){row([致谢：#s("acknowledgements")])}
  let bibliography=if slots.bib_entries.len()>0 or has("bibliography"){
    block(sticky:true,row([参考文献：],fs:9pt,font:zh-sans,gap:lead))
    render-bib(s("bibliography"),size:9pt,leading:4.2pt,entry-spacing:4.2pt,hanging-indent:0pt)
  }else{[]}
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    let end=block(width:100%,{
      row(g("title_en"),fs:12pt,font:latin-serif,weight:"bold",where:center,gap:7pt)
      if authors.len()>0{row(names(en:true),fs:10pt,font:latin-serif,where:center,gap:5pt)}
      if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],fs:10pt,font:latin-serif,indent:2em,gap:3pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10pt,font:latin-serif,indent:2em,gap:3pt)}
    })
    // A full-width parent float can push the final reference below itself.
    // Start the full-width English block after all references in normal flow.
    set page(..frame,columns:1)
    if bibliography!=[]{
      context{
        let total=measure(bibliography,width:(width - gutter)/2).height
        if total < 1020pt{
          block(width:100%,height:total/2 + 30pt,columns(2,gutter:gutter,bibliography))
        }else{columns(2,gutter:gutter,bibliography)}
      }
      v(12pt)
    }
    end
  }else{bibliography}
}
