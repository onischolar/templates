#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let present(k)=k in slots
  let blind=meta.is_blind
  let english=g("body_language")=="en"
  let doctor=g("degree_type")=="doctor"
  let degree=if doctor{"博士論文"}else{"碩士論文"}
  let degree-en=if doctor{"Doctoral Dissertation"}else{"Master’s Thesis"}
  let title-zh=if english{g("title_zh")}else{meta.title}
  let title-en=if english{meta.title}else{g("title_en")}
  let person=if blind{""}else{meta.authors.map(a=>a.name).join("、")}
  let person-zh=if english{g("candidate_translation")}else{person}
  let person-en=if english{person}else{g("candidate_translation")}
  let y=g("year_ce")
  let m=g("month")
  let date=y>=1912 and m>=1 and m<=12
  let months=("January","February","March","April","May","June","July","August","September","October","November","December")
  let line-item(c,s:18pt,en:false)=if c!=""{block(breakable:false,{
    set text(font:if en{latin-serif}else{zh-kai},size:s,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:1em,bottom-edge:0pt)
    set par(leading:s/2,spacing:s/2,first-line-indent:0pt)
    c
  })}
  let centered(c,s:18pt,en:false)=align(center,line-item(c,s:s,en:en))
  let two(zh,en)={
    centered(zh)
    centered(en,en:true)
  }
  let title-page={
    set text(font:zh-kai,lang:"zh",region:"TW")
    centered("國立臺灣大學"+g("college")+g("programme"))
    centered(degree)
    v(5pt)
    centered(g("programme_en"),s:14pt,en:true)
    centered(g("college_en"),s:14pt,en:true)
    centered("National Taiwan University",s:16pt,en:true)
    centered(degree-en,s:16pt,en:true)
    v(1fr)
    two(title-zh,title-en)
    if not blind and (person-zh!="" or person-en!=""){v(1fr);two(person-zh,person-en)}
    if not blind and (g("advisor")!="" or g("advisor_en")!=""){
      v(1fr)
      two(if g("advisor")!=""{"指導教授："+g("advisor")}else{""},if g("advisor_en")!=""{"Advisor: "+g("advisor_en")}else{""})
    }
    v(1fr)
    if date{two("中華民國 "+str(y - 1911)+" 年 "+str(m)+" 月",months.at(m - 1)+" "+str(y))}
  }
  let vert(s,size)=if s!=""{
    stack(dir:ttb,spacing:1pt,..s.clusters().map(c=>align(center,text(font:zh-kai,size:size,c))))
  }
  set document(title:meta.title,author:if blind{()}else{meta.authors.map(a=>a.name)})
  set page(paper:"a4",margin:(top:40mm,bottom:30mm,x:30mm),numbering:none,header:none,footer:none)
  if g("output_format")=="spine"{
    let title-letters=title-zh.clusters()
    let spine-date=if date{(str(y - 1911),"年",str(m),"月")}else{()}
    page(width:calc.max(g("spine_width"),8)*1mm,height:297mm,margin:(x:0pt,y:14mm),numbering:none,{
      if g("programme")!="" and g("spine_width")>=11{
        grid(columns:(1fr,1fr),align:center,vert(g("programme"),10pt),vert("國立臺灣大學",12pt))
      }else{
        align(center,vert("國立臺灣大學",12pt))
        align(center,vert(g("programme"),10pt))
      }
      v(1fr)
      align(center,vert(degree,12pt))
      v(1fr)
      if title-letters.len()>32 and g("spine_width")>=11{
        let i=calc.ceil(title-letters.len()/2)
        grid(columns:(1fr,1fr),align:center,vert(title-letters.slice(i).join(""),14pt),vert(title-letters.slice(0,i).join(""),14pt))
      }else{align(center,vert(title-zh,14pt))}
      v(1fr)
      if not blind and person-zh!=""{align(center,vert(person-zh+"撰",11pt))}
      if date{align(center,stack(dir:ttb,spacing:1pt,..spine-date.map(part=>align(center,text(font:zh-kai,size:10pt,part)))))}
    })
  }else{
    title-page
    if g("output_format")!="print_cover"{
      pagebreak()
      set page(margin:(top:30mm,bottom:20mm,x:30mm),numbering:"i",number-align:bottom+center,footer:auto)
      let front-heading(t)=align(center,heading(numbering:none,t))
      let name(t)=front-heading(t)
      let style(en)=it=>{
        let step=if en{12pt}else{6pt}
        set text(font:if en{latin-serif}else{zh-kai},size:12pt,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:1em,bottom-edge:0pt)
        set par(justify:true,leading:step,spacing:step,first-line-indent:0pt)
        it
      }
      show:style(english)
      show heading:it=>block(sticky:true,above:if it.level==1{13pt}else{9pt},below:6pt,{
        set text(font:if english{latin-serif}else{zh-kai},size:if it.level==1{15pt}else{12pt},weight:"bold")
        if it.numbering!=none{context [#counter(heading).display(it.numbering)#h(.65em)]}
        it.body
      })
      set table(inset:(x:3pt,y:3pt))
      show table:set text(size:10.5pt)
      show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      show figure.where(kind:table):set figure(supplement:[表])
      show figure.where(kind:image):set figure(supplement:[圖])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption.where(position:top):set block(sticky:true)
      show figure.caption:set text(size:10.5pt)
      show figure.caption:set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
      set figure.caption(separator:h(.7em))
      set math.equation(numbering:"(1)",number-align:right)
      show regex("[!-~]{46,}"): x=>x.text.clusters().chunks(10).map(c=>c.join("")).join(sym.zws)
      let add-approval=not blind and g("approval_pdf")!=""
      if add-approval{
        page(background:image("/"+g("approval_pdf"),page:1,width:210mm,height:297mm),{
          counter(page).update(1)
          show heading:it=>hide(it.body)
          heading(numbering:none)[口試委員會審定書]
        })
      }else{
        counter(page).update(1)
      }
      if not blind{
        if present("preface"){
          name([序言]);slots.preface;pagebreak(weak:true)
        }else if present("acknowledgements"){
          name([誌謝]);slots.acknowledgements;pagebreak(weak:true)
        }
      }
      let abstract(k,en)=if present(k){
        name(if en{[英文摘要]}else{[中文摘要]})
        style(en)({
          slots.at(k)
          let words=if en{meta.keywords_en_list}else{meta.keywords_list}
          if words.len()>0{parbreak();[#strong(if en{[Keywords: ]}else{[關鍵詞：]})#words.join(if en{"; "}else{"、"})]}
        })
        pagebreak(weak:true)
      }
      abstract("abstract",false)
      abstract("abstract-en",true)
      name([目次])
      outline(title:none,indent:1.2em)
      context{
        if query(figure.where(kind:image)).len()>0{
          pagebreak(weak:true);name([圖次]);outline(title:none,target:figure.where(kind:image))
        }
        if query(figure.where(kind:table)).len()>0{
          pagebreak(weak:true);name([表次]);outline(title:none,target:figure.where(kind:table))
        }
      }
      pagebreak(weak:true)
      set page(numbering:"1")
      counter(page).update(1)
      set heading(numbering:(..ns)=>{
        let nn=ns.pos()
        if nn.len()==1{if english{"Chapter "+str(nn.first())}else{numbering("第一章",nn.first())}}else{numbering("1.1",..nn)}
      })
      set par(first-line-indent:(amount:if english{0pt}else{24pt},all:true))
      slots.body
      if (slots.at("bibliography",default:none) not in (none,[],[ ])){
        pagebreak(weak:true);name([參考文獻]);render-bib(slots.bibliography,size:12pt,leading:if english{12pt}else{6pt},entry-spacing:if english{12pt}else{6pt})
      }
      if present("appendix"){
        pagebreak(weak:true)
        name([附錄])
        {set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}
      }
    }
  }
}
