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
  let size=9.9pt
  let pitch=14.2pt
  let lead=pitch - size
  let width=482.7pt
  let gutter=18.5pt
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:calc.max(.25*fs,pitch - fs),spacing:lead,first-line-indent:0pt,justify:where==left)
      align(where,if indent>0pt{[#h(indent,weak:false)#c]}else{c})
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let folio=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},text(size:9pt,counter(page).display()))
  let head=context{
    let t=if g("short_title")!=""{g("short_title")}else{meta.title}
    set text(size:9pt,font:face)
    grid(columns:(auto,auto,1fr),gutter:8pt,text(weight:"bold")[远程教育杂志],g("section"),align(right,if measure(t).width < width *.57{t}else{[]}))
    v(2pt)
    line(length:100%,stroke:.5pt)
  }
  let frame=(width:210mm,height:285mm,margin:(inside:60.5pt,outside:52pt,top:76pt,bottom:52pt),header:head,header-ascent:28pt,footer-descent:14pt,numbering:none,footer:folio,binding:left)
  set page(..frame,columns:2)
  set columns(gutter:gutter)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote.entry(gap:4pt,indent:1.5em,clearance:8pt,separator:line(length:94pt,stroke:.4pt))
  show footnote.entry:set text(size:8.2pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.4pt,spacing:3.4pt)
  let us=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).dedup()
  let getunit(n)=authors.map(a=>a.affiliation_list).flatten().find(u=>u.name==n)
  let loc=g("unit_locations").split("\n")
  let loc-en=g("unit_locations_en").split("\n")
  let anum(a)=a.affiliation_list.map(u=>us.position(n=>n==u.name)+1).dedup().map(str).join(",")
  let people(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>{
    let nm=if en and a.at("name_en",default:"") not in (none,""){a.name_en}else{a.name}
    [#nm#if us.len()>1 and anum(a)!=""{super(anum(a))}]
  }).join("　")
  let unit-lines(en:false)={
    let names=us.enumerate().map(((i,n))=>{
      let item=getunit(n)
      let val=if en{item.at("name_en",default:"")}else{n}
      let val=if val in (none,""){n}else{val}
      let town=if en{loc-en.at(i,default:"")}else{loc.at(i,default:"")}
      [#if us.len()>1{[#(i+1). ]}#val#if town!=""{if en{[, #town]}else{[，#town]}}]
    })
    if names.len()>0{
      for (i,n) in names.enumerate(){
        row([#if i==0{[（]}#n#if i==names.len()-1{[）]}else if en{[;]}else{[；]}],fs:8.2pt,font:if en{latin-serif}else{zh-kai},where:center,gap:lead)
      }
    }
  }
  let summary=block(width:100%,{
    if has("abstract"){row([#text(font:zh-sans,weight:"bold")[[摘　要]]#s("abstract")],fs:8.9pt,font:zh-kai,gap:0pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[[关键词]]#meta.keywords_list.join("；")],fs:8.9pt,font:zh-kai,gap:0pt)}
    if g("clc")!="" or g("classification")!=""{row([#if g("clc")!=""{[[中图分类号]#g("clc")]}#if g("classification")!=""{[#h(2em)#text[[文献标识码]]#g("classification")]}],fs:8.9pt,font:zh-kai,gap:0pt)}
  })
  let front=block(width:100%,{
    v(26pt)
    pad(x:18pt,row(meta.title,fs:18pt,font:zh-sans,where:center,gap:5pt))
    if g("subtitle")!=""{row([#text(fill:rgb("#346874"))[——#g("subtitle")]],fs:14pt,font:zh-kai,where:center,gap:5pt)}
    if authors.len()>0{v(15pt);row(authors.map(a=>a.name).join("　"),fs:10.5pt,font:zh-kai,where:center,gap:0pt)}
    if has("abstract") or meta.keywords_list.len()>0 or g("clc")!="" or g("classification")!=""{v(19pt);pad(x:20pt,summary)}
  })
  let details=block(width:100%,{
    if g("funding")!="" or g("author_bio")!="" or authors.len()>0 or g("contact")!=""{
      line(length:94pt,stroke:.4pt)
      v(4pt)
      if g("funding")!=""{row([#strong[基金项目：]#g("funding")],fs:8.2pt,gap:0pt)}
      let bios=authors.map(a=>{
        let unit=a.affiliation_list.map(u=>u.name).dedup().map(n=>{let town=loc.at(us.position(v=>v==n),default:"");[#n#if town!=""{[（#town）]}]})
        let mail=a.at("email",default:"")
        [#a.name#if unit.len()>0{[，#unit.join("、")]}#if mail not in (none,""){[，#mail]}]
      }).join("；")
      if g("author_bio")!="" or bios not in (none,[],""){row([#strong[作者简介：]#bios#if g("author_bio")!="" and bios not in (none,[],""){[；]}#g("author_bio")],fs:8.2pt,gap:0pt)}
      if g("contact")!=""{row([#strong[联系方式：]#g("contact")],fs:8.2pt,gap:0pt)}
    }
  })
  context{
    let tall=measure(front,width:width).height>500pt
    if tall{set page(..frame,columns:1);front}else{place(top,scope:"parent",float:true,clearance:15pt,front)}
    if not blind and (g("funding")!="" or g("author_bio")!="" or authors.len()>0 or g("contact")!=""){
      if not tall and measure(details,width:width).height < 150pt{place(bottom,scope:"parent",float:true,clearance:7pt,details)}else{details}
    }
  }
  let nfmt(..ns)={let a=ns.pos();let n=a.last();if a.len()==1{[#numbering("一",n)、]}else if a.len()==2{[（#numbering("一",n)）]}else if a.len()==3{[#n.]}else{[（#n）]}}
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:if h.level==1{pitch}else{lead},below:lead,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{left}else{left},pad(left:2em,text(font:if h.level<=2{zh-sans}else if h.level==3{zh-kai}else{face},size:if h.level==1{11.4pt}else{10.5pt},weight:"regular",[#n#h.body])))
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
    set text(size:8.9pt,font:zh-sans)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:.35pt)
    show table:set text(size:8.2pt,font:zh-kai)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=if f.scope=="parent" or page.columns==1{width}else{(width - gutter)/2}
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("jde-table-start-"+str(no))
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      args.insert("stroke",.4pt)
      args.insert("fill",(_,y)=>if y==1{luma(82%)}else{none})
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
        let next=pos.page>first.page or (page.columns>1 and f.scope!="parent" and first.x < 105mm and pos.x > 105mm)
        if next{block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(left,text(font:zh-sans,size:8.2pt)[续表 #no])))}
      })
      let newt=if head.func()==table.header{
        table(..args,table.header(repeat:true,title,..head.children),..cells.slice(1))
      }else{table(..args,..cells)}
      let content=block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:w).height>10*pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        newt
        bits.slice(1).join()
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:5pt,content)}else{content}
    }
  }

  s("body")
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has("appendix"){ render-appendix(s("appendix")) }
  if not blind and has("acknowledgements"){row([致谢：#s("acknowledgements")],fs:8.9pt,indent:2em)}
  let bibliography=if slots.bib_entries.len()>0 or has("bibliography"){
    block(sticky:true,row([[参考文献]],fs:8.9pt,font:zh-sans,gap:lead))
    render-bib(s("bibliography"),size:8.2pt,leading:4.2pt,entry-spacing:4.2pt,hanging-indent:2em)
  }else{[]}
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
    let end=block(width:100%,{
      if g("title_en")!=""{row(g("title_en"),fs:10.5pt,font:latin-serif,weight:"bold",where:center,gap:5pt)}
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(people(en:true),fs:8.9pt,font:latin-serif,where:center,gap:3pt)}
    if (authors.any(a=>a.at("name_en",default:"") not in (none,"")) or authors.any(a=>a.at("affiliation_list",default:()).any(u=>u.at("name_en",default:"") not in (none,"")))) {unit-lines(en:true)}
      if has("abstract-en"){row([#strong[[Abstract]] #s("abstract-en")],fs:8.9pt,font:latin-serif,gap:3pt,indent:2em)}
      if meta.keywords_en_list.len()>0{row([#strong[[Keywords]] #meta.keywords_en_list.join("; ")],fs:8.9pt,font:latin-serif,gap:3pt,indent:2em)}
    })
    bibliography
    context{
      if not has("abstract-en") and meta.keywords_en_list.len()==0{end}
      else if measure(end,width:width).height < 340pt and measure(bibliography,width:(width - gutter)/2).height < 1150pt{
        place(bottom,scope:"parent",float:true,clearance:10pt,end)
      }else{set page(..frame,columns:1);end}
    }
  }else{bibliography}
}
