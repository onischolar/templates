#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let p(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let eu(u)={
    let a=raw.find(a=>a.name==u and p(a.at("name_en",default:"")))
    if a!=none{a.name_en}else{""}
  }
  let ca=au.filter(a=>a.at("corresponding",default:false))
  let author(a,en:false)={
    let n=if en{a.at("name_en",default:"")}else{a.name}
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }
  // The official manuscript specification uses 40 text-grid lines in the
  // A4 text frame. This gives 17.4325pt baseline pitch at the specified margins.
  let pitch=(29.7cm - 3cm - 2.1cm)/40
  let gutter=2.1cm
  let full(c,font:zh-serif,size:10.5pt,step:pitch,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(0pt,step - size),spacing:calc.max(0pt,step - size),justify:where==left)
    align(where,c)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  let vol=if p(g("volume")) and p(g("issue")){[第 #g("volume") 卷　第 #g("issue") 期]}else{[]}
  let ven=if p(g("volume")) and p(g("issue")){[Vol. #g("volume") No. #g("issue")]}else{[]}
  let dt=if p(g("year")) and p(g("month")){[#g("year") 年 #g("month") 月]}else{[]}
  let den=if p(g("year")) and p(g("month_en")){[#g("month_en") #g("year")]}else{[]}
  let title=if p(g("running_title")){g("running_title")}else{meta.title}
  set page(paper:"a4",margin:(top:3cm,bottom:2.1cm,x:gutter),header-ascent:2pt,footer:none,header:context{
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
    let n=counter(page).get().first()
    if n==1{
      block(width:100%,height:30pt,{
        place(top+left,dy:-2.9pt,vol)
        place(top+right,dy:-2.4pt,dt)
        place(top+center,dy:-3.1pt,text(size:10.5pt)[木材科学与技术])
        place(top+left,dy:7.7pt,text(font:latin-serif,ven))
        place(top+right,dy:8.1pt,text(font:latin-serif,den))
        place(top+center,dy:9pt,text(font:latin-serif,size:10.5pt)[Chinese Journal of Wood Science and Technology])
        place(top+center,dy:26.5pt,line(length:100%,stroke:.425pt))
      })
    }else{
      block(width:100%,height:16pt,{
      if calc.odd(n){
        let prefix=if named and au.len()>0{[#au.first().name#if au.len()>1{[，等]}：]}else{[]}
        let chars=title.clusters()
        let count=calc.min(chars.len(),33)
        let line-title(k)=[#prefix#chars.slice(0,k).join()#if k < chars.len(){[…]}]
        while count>1 and measure(line-title(count)).width > 280pt{count -= 1}
        place(top+left,dy:-3.8pt,if p(g("issue")){[第 #g("issue") 期]}else{[]})
        place(top+center,dy:-3.8pt,line-title(count))
        place(top+right,dy:-3.8pt,str(n))
      }else{
        place(top+left,dy:-3.8pt,str(n))
        place(top+center,dy:-3.8pt,[木材科学与技术])
        place(top+right,dy:-3.8pt,if p(g("volume")){[第 #g("volume") 卷]}else{[]})
      }
      place(top+center,dy:13.25pt,line(length:100%,stroke:.425pt))
      })
    }
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - 10.5pt,spacing:2*pitch - 10.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt)
  show heading.where(level:1):set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading:set block(sticky:true,above:pitch - 10.5pt,below:pitch - 10.5pt)
  show heading.where(level:1):set block(sticky:true,above:2*pitch - 10.5pt,below:pitch - 10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  let lower-head(hd)=context{
    if hd.numbering==none{hd}else{
      let no=numbering(hd.numbering,..counter(heading).at(hd.location()))
      block(width:100%,sticky:true,above:pitch - 10.5pt,below:pitch - 10.5pt,[#text(font:latin-serif,weight:"bold")[#no] #h(.65em)#text(font:zh-serif,weight:"regular",hd.body)])
    }
  }
  show heading.where(level:2):lower-head
  show heading.where(level:3):lower-head
  show heading.where(level:4):lower-head
  show heading.where(level:1):h=>context{
    let before=query(selector(heading).before(h.location())).filter(x=>x.location()!=h.location())
    let after=query(selector(heading).after(h.location())).filter(x=>x.location()!=h.location()).first(default:none)
    if before.len()==0 and repr(h.body) in ("[前言]","[引言]","[绪论]") and (after==none or after.level==1){counter(heading).update((0,))}else{h}
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,{
    set text(font:zh-sans,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure.where(kind:image):set block(above:8pt,below:8pt)
  show figure.where(kind:image):f=>context{
    let no=if f.caption==none{none}else{numbering(f.numbering,..f.caption.counter.at(f.location()))}
    show block.where(above:.35em):b=>if b.body.func()==align{b}else{
      if no==none{b}else{full([Fig. #no #b.body],font:latin-serif,size:9pt,step:13pt,weight:"bold",where:center,above:3pt)}
    }
    f
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Tab. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let title=block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;if p(eng){full(eng,font:latin-serif,size:9pt,step:13pt,weight:"bold",where:center)}})
      let wid=21cm - 2*gutter
      if measure(t,width:wid).height+measure(title,width:wid).height+measure(note,width:wid).height <= 150pt{
        block(width:100%,breakable:false,{title;align(center,t);note})
      }else{
        show block:set block(breakable:true)
        title
        align(center,t)
        note
      }
      v(8pt)
    }
  }
  set table(align:left+top,stroke:none,inset:(x:3pt,y:2.5pt))
  show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let front=block(width:100%,{
    if p(g("doi")) or p(g("special_column")){full([#g("special_column")#if p(g("doi")){[　DOI: #g("doi")]}],font:zh-serif,size:10.5pt,below:5pt)}
    full(meta.title,font:zh-sans,size:22pt,step:27pt,where:center,weight:"bold",below:pitch,sticky:true)
    if au.len()>0{full(au.map(a=>author(a)).join("，"),font:zh-kai,size:14pt,step:pitch,where:center,below:4pt,sticky:true)}
    if units.len()>0{full([（#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；")）],font:zh-serif,size:8pt,step:12pt,where:center,below:pitch,sticky:true)}
    if p(s("abstract")){full([#text(font:zh-sans,weight:"bold")[摘要：]#s("abstract")],font:zh-kai,size:9pt,step:pitch,below:4pt,sticky:meta.keywords_list.len()>0)}
    if meta.keywords_list.len()>0{full([#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:9pt,step:pitch,below:4pt)}
    let codes=(("中图分类号：",g("clc")),("文献标识码：",g("document_code")),("文章编号：",g("article_number"))).filter(((l,v))=>p(v))
    if codes.len()>0{full(codes.map(((l,v))=>[#text(font:zh-sans,l)#v]).join("　　"),font:zh-kai,size:9pt,step:pitch)}
    if p(g("title_en")){full(g("title_en"),font:latin-serif,size:14pt,step:20pt,where:center,weight:"bold",above:pitch,below:pitch,sticky:true)}
    let ena=au.filter(a=>p(a.at("name_en",default:"")))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:10.5pt,step:pitch,where:center,below:4pt,sticky:true)}
    if units.any(u=>p(eu(u))){full([(#units.enumerate().filter(((i,u))=>p(eu(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#eu(u)]).join("; "))],font:latin-serif,size:8pt,step:12pt,where:center,below:pitch,sticky:true)}
    if p(s("abstract-en")){full([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10.5pt,step:pitch,below:4pt,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{full([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,step:pitch)}
  })
  let first=if p(g("first_bio")){g("first_bio")}else if au.len()>0 and p(au.first().at("email",default:"")){[#au.first().name，Email: #au.first().email]}else{[]}
  let cor=if p(g("corresponding")){g("corresponding")}else{ca.map(a=>[#a.name#if p(a.at("email",default:"")){[，Email: #a.email]}]).join("；")}
  let notes=block(width:100%,{
    if p(g("received")) or p(g("revised")){full([#if p(g("received")){[收稿日期：#g("received")]}#if p(g("received")) and p(g("revised")){[；]}#if p(g("revised")){[修改日期：#g("revised")]}],size:8pt,step:12pt,below:4pt)}
    if named and p(g("funding")){full([基金项目：#g("funding")],size:8pt,step:12pt,below:4pt)}
    if named and p(first){full([作者简介：#first],size:8pt,step:12pt,below:4pt)}
    if named and p(cor){full([通讯作者：#cor],size:8pt,step:12pt)}
  })
  front
  if p(g("received")) or p(g("revised")) or named and (p(g("funding")) or p(first) or p(cor)){place(bottom,float:true,clearance:12pt,block(width:100%,{line(length:35%,stroke:.5pt);notes}))}
  v(pitch)
  s("body")
  if p(s("appendix")){
    let appendix-content = s("appendix")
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
  if named and p(s("acknowledgements")){full([志谢：#s("acknowledgements")],font:zh-kai,size:9pt,above:pitch)}
  if p(s("bibliography")) or slots.bib_entries.len()>0{
    full([参考文献：],font:zh-sans,size:10.5pt,weight:"bold",above:pitch,below:6pt,sticky:true)
    set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    render-bib(s("bibliography"),size:7.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:18pt)
  }
}
